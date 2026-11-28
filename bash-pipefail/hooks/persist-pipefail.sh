#!/usr/bin/env bash
# SessionStart/CwdChanged hook. Appends `set -o pipefail` to CLAUDE_ENV_FILE so
# every later Bash tool command runs with pipefail (a pipeline fails if any
# stage fails). CwdChanged clears CLAUDE_ENV_FILE, so this hook re-appends on
# every cwd change. On SessionStart it also emits additionalContext so the
# model knows pipefail is already on.
set -euo pipefail

payload=$(cat)
event=$(jq --raw-output '.hook_event_name // empty' <<<"${payload}")

if [[ -n "${CLAUDE_ENV_FILE:-}" ]]; then
  echo 'set -o pipefail' >> "${CLAUDE_ENV_FILE}"
fi

if [[ "${event}" == "SessionStart" ]]; then
  jq --null-input '{
    hookSpecificOutput: {
      hookEventName: "SessionStart",
      additionalContext: "pipefail is enabled for every Bash tool command in this session: a pipeline fails if any stage fails, not just the last one."
    }
  }'
fi
