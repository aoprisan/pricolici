set shell := ["bash", "-euo", "pipefail", "-c"]

export PATH := env("HOME") / ".blood/bin:" + env("PATH")

default: all

# Everything that exists so far. `demo` joins in Phase 4.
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
    files=$(ls *.blood | grep -v -e '_tests\.blood$' -e '^package\.blood$')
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

demo:
    @echo "error: the demo arrives in Phase 4" >&2; exit 1
