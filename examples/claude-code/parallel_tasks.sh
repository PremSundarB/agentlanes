#!/usr/bin/env bash
# Run several headless Claude Code agents on one repo, each in its own
# agentlanes workspace, then check for conflicts and merge.
#
#   cd your-repo
#   path/to/parallel_tasks.sh "fix-typos:Fix spelling mistakes in the docs" \
#                             "add-tests:Add unit tests for src/util.py"
#
# Each argument is NAME:PROMPT. Requires `claude` and `agentlanes` on PATH.
set -euo pipefail

[ $# -gt 0 ] || { sed -n '2,10p' "$0"; exit 2; }

pids=()
names=()
for spec in "$@"; do
  name=${spec%%:*}
  prompt=${spec#*:}
  agentlanes new -q "$name" >/dev/null
  names+=("$name")
  # Each agent runs with its working directory set to its own snapshot.
  agentlanes run "$name" -- claude -p "$prompt" --permission-mode acceptEdits \
    > ".agentlanes/workspaces/$name/agent.log" 2>&1 &
  pids+=($!)
  echo "started $name (pid $!)"
done

for pid in "${pids[@]}"; do wait "$pid" || true; done
echo
agentlanes list
echo
agentlanes conflicts || true
echo
# Merge in the order given; fall back to a line-level merge on overlaps.
agentlanes merge --policy merge3 "${names[@]}" || {
  echo
  echo "Some workspaces did not merge. Inspect with 'agentlanes diff NAME', then either"
  echo "'agentlanes merge --policy rerun NAME' and re-run that agent, or merge by hand."
}
