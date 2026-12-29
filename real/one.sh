#!/usr/bin/env bash
# One run: one.sh DIR ENTRY SCENARIO SEED, with `part` and `load` set. Writes the counts of the real server and
# of the simulator to DIR/counts-*.
set -euo pipefail
dir=$1 entry=$2 scenario=$3 seed=$4
name=$scenario-$entry-$seed
"$dir/real" serve "$entry" "$scenario" "$part" > "$dir/port-$name" &
server=$!
trap 'kill "$server" 2>/dev/null || true' EXIT
for _ in $(seq 100); do [ -s "$dir/port-$name" ] && break; sleep 0.05; done
{
    timeout $((3 * part / 1000 + 30)) \
        "$dir/real" drive "$(cat "$dir/port-$name")" "$entry" "$scenario" "$part" "$load" "$seed"
    "$dir/real" sim "$entry" "$scenario" "$part" "$load" "$seed"
} > "$dir/counts-$name"
# Fails if the server did, or if a permit went missing.
wait "$server"
