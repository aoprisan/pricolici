set shell := ["bash", "-euo", "pipefail", "-c"]

export PATH := env("HOME") / ".blood/bin:" + env("PATH")

default: all

# Everything that decides whether a change is done.
all: check test lint refusals

check:
    blood check --all-errors

test:
    blood test

# `blood lint` exits 0 on advice, so insist on zero findings. Then check that the core is pure.
lint: purity
    @out=$(blood lint 2>&1) || { echo "$out"; exit 1; }; echo "$out"; grep -qx 'ok: 0 lint findings' <<<"$out"

# `caps: []` still allows std.perf.now_ns() and functions that `needs` a service, so search for them.
purity:
    #!/usr/bin/env bash
    set -euo pipefail
    files=$(ls core/*.blood | grep -v -e '_tests\.blood$' -e '/package\.blood$')
    # Ignore comments, then look for ambient services, host namespaces and floats.
    if grep -nE '\bneeds\b|\bstd\.(perf|sys|os|tasks|sync|rt|rand|time|Unsafe|Log)\b|\bdbg\(|\bf(32|64)\b' $files \
        | grep -vE '^[^:]+:[0-9]+:[[:space:]]*//'; then
        echo "error: the core must stay pure (see CLAUDE.md)" >&2
        exit 1
    fi
    echo "ok: core is pure"

# Leaked, forged and reused permits must not compile.
refusals:
    @refusals/check.sh

# Fixed and Gradient over time, on one seed.
demo seed="1":
    @blood run --release demo.main -- {{seed}}

# Compares every limiter over 20 seeds in 8 settings, and rewrites RESULTS.md.
results:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    blood build --release demo.main -o "$work/demo"
    parallel=$(nproc)
    for s in slower fewer; do for load in 300 600 900 1500; do echo "$s $load"; done; done \
        | xargs -P "$parallel" -L 1 bash -c '"$0/demo" results "$1" "$2" > "$0/$1-$2"' "$work"
    {
        cat demo/results-head.md
        for s in slower fewer; do for load in 300 600 900 1500; do cat "$work/$s-$load"; done; done
    } > "$work/all"
    cp "$work/all" RESULTS.md

# Compares the modes of an older commit with today's on fresh seeds, and rewrites RESULTS-modes.md.
judge old="021729e":
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    mkdir "$work/src"
    git archive {{old}} core | tar x -C "$work/src"
    cp -r demo "$work/src/"
    pin=$(sed -n 's/^ *toolchain: \("[^"]*"\).*/\1/p' workspace.blood)
    echo "Workspace { members: [\"core\", \"demo\"], toolchain: $pin }" > "$work/src/workspace.blood"
    (cd "$work/src/core" && blood pkg lock --offline > /dev/null)
    (cd "$work/src" && blood build --release demo.main -o "$work/old")
    blood build --release demo.main -o "$work/new"
    for v in old new; do for s in slower fewer; do for load in 450 750 1200 2000; do
        echo "$v $s $load"
    done; done; done | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" | sed "s/^/$1 /" > "$0/$1-$2-$3"' "$work"
    cat "$work"/old-* "$work"/new-* | "$work/new" judge > "$work/tables"
    cat demo/judge-head.md "$work/tables" > RESULTS-modes.md

# The core of commit b20f3bb without one or both of its changes to the modes, built as DIR/NAME.
[private]
variant dir name undo_latency undo_room:
    #!/usr/bin/env bash
    set -euo pipefail
    src="{{dir}}/src-{{name}}"
    mkdir "$src"
    git archive b20f3bb core | tar x -C "$src"
    # Replaces a line's text, and fails if it isn't there exactly once.
    swap() {
        [ "$(grep -cF -- "$2" "$src/core/$1")" = 1 ] || { echo "error: '$2' isn't in $1 once" >&2; exit 1; }
        python3 -I -c 'import sys; p, a, b = sys.argv[1:]; s = open(p).read(); open(p, "w").write(s.replace(a, b))' \
            "$src/core/$1" "$2" "$3"
    }
    if [ {{undo_latency}} = yes ]; then swap mode.blood ' && s.pressure >= t.overload' ''; fi
    if [ {{undo_room}} = yes ]; then
        swap limiter.blood 'l.room = next_room(l.room, limit, signals, c)' 'l.room = c.probe_slots'
        swap limiter.blood 'l.room = std.num.max(limit / 2, probe_slots)' 'l.room = probe_slots'
        swap limiter.blood 'min_dwell_ns, l.room >= limit, signals' 'min_dwell_ns, true, signals'
    fi
    cp -r demo "$src/"
    pin=$(sed -n 's/^ *toolchain: \("[^"]*"\).*/\1/p' workspace.blood)
    echo "Workspace { members: [\"core\", \"demo\"], toolchain: $pin }" > "$src/workspace.blood"
    cd "$src/core" && blood pkg lock --offline > /dev/null
    cd .. && blood build --release demo.main -o "{{dir}}/{{name}}"

# Undoing both changes must give the modes of Phase 3 exactly, or `just split` compares the wrong things.
split-control:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just variant "$work" neither yes yes
    mkdir "$work/old" && git archive 021729e core | tar x -C "$work/old"
    cp -r demo "$work/src-neither/workspace.blood" "$work/old/"
    (cd "$work/old/core" && blood pkg lock --offline > /dev/null && cd .. && blood build --release demo.main -o "$work/phase3")
    for v in neither phase3; do for s in slower fewer; do for load in 450 750 1200 2000; do
        echo "$v $s $load"
    done; done; done | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" > "$0/$1-$2-$3"' "$work"
    cat "$work"/neither-* > "$work/a" && cat "$work"/phase3-* > "$work/b"
    cmp "$work/a" "$work/b" && echo "ok: $(wc -l < "$work/a") runs are identical"

# Judges the two changes to the modes apart, on seeds of their own, and rewrites RESULTS-split.md.
split:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just variant "$work" neither yes yes
    just variant "$work" latency no yes
    just variant "$work" room yes no
    just variant "$work" both no no
    for v in neither latency room both; do for s in slower fewer; do for load in 400 700 850 1800; do
        echo "$v $s $load"
    done; done; done | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" | sed "s/^/$1 /" > "$0/$1-$2-$3"' "$work"
    cat "$work"/{neither,latency,room,both}-* | "$work/both" split > "$work/tables"
    cat demo/split-head.md "$work/tables" > RESULTS-split.md
