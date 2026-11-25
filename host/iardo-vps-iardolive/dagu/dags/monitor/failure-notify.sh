#!/bin/sh
# Usage: failure-notify.sh
# Runs as the "exit" handler of every DAG, set in "configs/base.yaml".
# Needs DAGU_NTFY_TOKEN, DAG_NAME, DAG_RUN_ID and DAG_RUN_STATUS in the environment.
# Sends at most one notification per day for each DAG.
#
# NOTE:
# The "exit" handler is used because a step with "continue_on: failed" ends the run
# as partially succeeded, and the "failure" handler never runs for that.
case "$DAG_RUN_STATUS" in
  succeeded|success|aborted|cancelled|canceled) exit 0 ;;
esac

state="/var/lib/dagu/failure-notified-$DAG_NAME"
today=$(date +%F)

[ "$(cat "$state" 2>/dev/null)" = "$today" ] && exit 0

curl -sS --fail-with-body -X POST \
  -H "Authorization: Bearer $DAGU_NTFY_TOKEN" \
  -H "Title: Dagu: $DAG_NAME did not succeed" \
  -H "Priority: high" \
  -H "Tags: rotating_light" \
  -d "Status: $DAG_RUN_STATUS
Failed steps: ${DAG_FAILED_STEPS:-none}
Run: $DAG_RUN_ID" \
  https://ntfy.iardo.live/servers-monitoring &&
  echo "$today" > "$state"
