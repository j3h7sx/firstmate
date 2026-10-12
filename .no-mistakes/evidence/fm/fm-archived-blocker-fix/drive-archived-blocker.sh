#!/usr/bin/env bash
# Live drive: real tasks-axi prunes a Done blocker into the archive, then the
# real bin/fm-fleet-snapshot.sh (target and base commit) reads the lab home.
set -u
WT=$1 BASE=$2 LAB=$3 ARCHIVE_REL=$4
cd "$LAB"
printf 'backend = "markdown"\n\n[markdown]\npath = "data/backlog.md"\narchive = "%s"\ndone_keep = 1\n' "$ARCHIVE_REL" > .tasks.toml
echo "== .tasks.toml"; cat .tasks.toml
T() { echo "\$ tasks-axi $*"; tasks-axi "$@" --file "$LAB/data/backlog.md" >/dev/null || echo "  (exit $?)"; }
T add blocker-a1 "Blocker work" --kind ship --repo alpha
T add dependent-b2 "Dependent work" --kind ship --repo alpha --blocked-by blocker-a1
T add filler-c3 "Later work" --kind ship --repo alpha
T done blocker-a1
T done filler-c3
echo '$ tasks-axi prune --keep 1'; tasks-axi prune --keep 1 --file "$LAB/data/backlog.md"
echo "== data/backlog.md"; cat data/backlog.md
echo "== $ARCHIVE_REL"; cat "$ARCHIVE_REL"
snap() { env -u NO_MISTAKES_GATE -u FM_ROOT_OVERRIDE -u FM_STATE_OVERRIDE -u FM_DATA_OVERRIDE -u FM_CONFIG_OVERRIDE -u FM_PROJECTS_OVERRIDE FM_HOME="$LAB" "$1/bin/fm-fleet-snapshot.sh" --json | jq -c '.backlog.records[] | select(.id=="dependent-b2") | {id,state,blocked_by_ids,unresolved_blocker_ids}'; }
echo "== snapshot, BASE commit 20dcbf91 (before fix)"; snap "$BASE"
echo "== snapshot, TARGET commit 5e2304c5 (after fix)"; snap "$WT"
