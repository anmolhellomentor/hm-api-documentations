#!/usr/bin/env bash
# Cron entry point: runs the hm-api-docs agent only when origin/development moved
# and the new commits touch a service, so idle runs cost no tokens.
set -euo pipefail
HM=/home/hello-mentor/Desktop/hm
DOCS=/home/hello-mentor/Desktop/hm-api-documentations
BRANCH=origin/development
export PATH="/home/hello-mentor/.nvm/versions/node/v24.21.0/bin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
# cron has no SSH agent; reuse the desktop keyring agent (the key has a passphrase).
export SSH_AUTH_SOCK="${SSH_AUTH_SOCK:-/run/user/$(id -u)/gcr/ssh}"
mkdir -p "$DOCS/logs"
LOG="$DOCS/logs/sync-$(date +%F).log"
exec 9>"$DOCS/.lock"; flock -n 9 || { echo "$(date -Is) already running" >>"$LOG"; exit 0; }

git -C "$HM" fetch origin --prune -q
HEAD_SHA=$(git -C "$HM" rev-parse "$BRANCH")
LAST=$(node -e "console.log(require('$DOCS/STATE.json').lastSyncedCommit ?? '')")

if [[ "$HEAD_SHA" == "$LAST" ]]; then echo "$(date -Is) up to date ${HEAD_SHA:0:7}" >>"$LOG"; exit 0; fi
if [[ -n "$LAST" ]] && [[ -z "$(git -C "$HM" diff --name-only "$LAST" "$HEAD_SHA" -- 'apps/*-service/**' libs packages)" ]]; then
  echo "$(date -Is) no service changes ${LAST:0:7}..${HEAD_SHA:0:7}" >>"$LOG"
  node -e "const f='$DOCS/STATE.json',s=require(f);s.lastSyncedCommit='$HEAD_SHA';s.lastSyncedAt=new Date().toISOString();require('fs').writeFileSync(f,JSON.stringify(s,null,2)+'\n')"
  exit 0
fi

echo "$(date -Is) syncing ${LAST:0:7}..${HEAD_SHA:0:7}" >>"$LOG"
cd "$DOCS"
echo "Run the sync job. AUTO_COMMIT=${AUTO_COMMIT:-0}." | claude -p --agent hm-api-docs \
  --allowedTools "Bash(git *)" "Bash(npx --yes @redocly/cli@1 *)" "Bash(node *)" "Bash(ls *)" "Bash(cat *)" "Bash(date *)" Read Write Edit Grep Glob \
  >>"$LOG" 2>&1
