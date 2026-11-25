#!/bin/bash
set -e
set -o pipefail

# A service's "data-backup.sh" calls this first, to skip quietly on a host
# where it isn't deployed, instead of dumping into a broken, empty backup file.
#
# Usage:
#   task-container-exists.sh <container> [container...]

for container in "$@"; do
  docker inspect "$container" > /dev/null 2>&1 || exit 1
done
