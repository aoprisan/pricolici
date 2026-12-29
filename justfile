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
