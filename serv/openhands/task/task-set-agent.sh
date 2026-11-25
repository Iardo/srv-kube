#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="openhands-web"
fullpath=$(cd "$(dirname "$0")" && pwd)

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# A fresh install starts with the Claude Code agent selected globally,
# every chat then fails with "Authentication required" even when an agent profile
# and an LLM profile are set, because the chat reads this global setting.
# "settings.json" only exists after the app has been opened once,
# on a first deploy this exits quietly and the next deploy applies it.
changed=$(docker exec -i $container_web python3 - <<'PY'
import json

path = "/home/openhands/.openhands/settings.json"
try:
    data = json.load(open(path))
except FileNotFoundError:
    print("no")
    raise SystemExit

agent = data.setdefault("agent_settings", {})
# "agent_context" cannot be null once the agent is not Claude Code.
if agent.get("agent_kind") == "openhands" and agent.get("agent_context") is not None:
    print("no")
    raise SystemExit

agent["agent_kind"] = "openhands"
if agent.get("agent_context") is None:
    agent["agent_context"] = {}
json.dump(data, open(path, "w"), indent=2)
print("yes")
PY
)

if [ "$changed" = "yes" ]; then
  echo "OpenHands agent set, restarting $container_web ..."
  docker restart $container_web > /dev/null
fi
