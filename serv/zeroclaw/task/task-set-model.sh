#!/bin/bash
set -e
set -o pipefail

# Globals
container_web="zeroclaw-web"
path_model="providers.models.custom.default.model"
fullpath=$(cd "$(dirname "$0")" && pwd)

bash "$fullpath/../../../utils/task/task-container-exists.sh" $container_web || exit 0

# NOTE:
# A ZEROCLAW_providers__... variable always wins over the dashboard,
# so the model is not passed that way, it is seeded here only when empty.
# After that it can be changed in the dashboard and it survives every deploy.
default_model=$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' $container_web \
  | sed -n 's/^LLM_DEFAULT_MODEL=//p')
[ -n "$default_model" ] || exit 0

current=$(docker exec $container_web zeroclaw config get $path_model 2>/dev/null | tail -n 1 || true)

if [ -z "$current" ]; then
  echo "ZeroClaw model set to $default_model, restarting $container_web ..."
  docker exec $container_web zeroclaw config set $path_model "$default_model" > /dev/null
  docker restart $container_web > /dev/null
fi
