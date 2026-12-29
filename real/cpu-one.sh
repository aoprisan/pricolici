#!/usr/bin/env bash
# One run against the backend that needs the processor: cpu-one.sh DIR NAME TROUBLE SEED, with `part` and `load`
# set. The server has cores 0 to 2 and the callers core 3, so run only one of these at a time. Writes the counts
# to DIR/counts-*.
set -euo pipefail
dir=$1 name=$2 trouble=$3 seed=$4
run=$trouble-$name-$seed
taskset -c 0-2 "$dir/real" speed "$dir/shop.db" "$trouble" "$name" "$seed" > "$dir/counts-$run"
taskset -c 0-2 "$dir/real" serve-cpu "$dir/shop.db" "$name" "$trouble" "$part" > "$dir/port-$run" &
server=$!
mkfifo "$dir/said-$run"
# In the second part of a run, the server only has one core. Tells at once when that part begins.
{
    if read -r word && [ "$word" = started ]; then
        sleep "$(bc <<< "scale=3; ($part + 100) / 1000")"
        taskset -acp 0 "$server" > /dev/null
        sleep "$(bc <<< "scale=3; $part / 1000")"
        taskset -acp 0-2 "$server" > /dev/null
    elif [ -n "${word:-}" ]; then
        echo "$word" >&2
    fi
} < "$dir/said-$run" &
helper=$!
trap 'kill "$server" "$helper" 2>/dev/null || true' EXIT
for _ in $(seq 200); do [ -s "$dir/port-$run" ] && break; sleep 0.05; done
timeout $((3 * part / 1000 + 30)) taskset -c 3 \
    "$dir/real" drive "$(cat "$dir/port-$run")" "$name" "$trouble" "$part" "$load" "$seed" \
    >> "$dir/counts-$run" 2> "$dir/said-$run"
wait "$helper"
# Fails if the server did, or if a permit went missing.
wait "$server"
