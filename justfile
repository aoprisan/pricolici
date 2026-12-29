set shell := ["bash", "-euo", "pipefail", "-c"]

export PATH := env("HOME") / ".blood/bin:" + env("PATH")

default: all

# Everything that decides whether a change is done.
all: fetch check test lint refusals real-check examples

# A fresh clone doesn't have the packages in package.lock yet.
fetch:
    @blood pkg fetch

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

# Installs the packages from Git, as a user would, and runs the examples. Needs Git and curl.
examples:
    @examples/check.sh

# Fixed and Gradient over time, on one seed.
demo seed="1":
    @blood run --release demo_cli.main -- {{seed}}

# Compares every limiter over 20 seeds in 8 settings, and rewrites RESULTS.md.
results:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    blood build --release demo_cli.main -o "$work/demo"
    parallel=$(nproc)
    for s in slower fewer; do for load in 300 600 900 1500; do echo "$s $load"; done; done \
        | xargs -P "$parallel" -L 1 bash -c '"$0/demo" results "$1" "$2" > "$0/$1-$2"' "$work"
    {
        cat demo/results-head.md
        for s in slower fewer; do for load in 300 600 900 1500; do cat "$work/$s-$load"; done; done
    } > "$work/all"
    cp "$work/all" RESULTS.md

# Compares the modes of Phase 3 with their first change, on seeds of their own, and rewrites RESULTS-modes.md.
judge:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just at "$work" old 021729e
    just at "$work" new b20f3bb
    for v in old new; do for s in slower fewer; do for load in 450 750 1200 2000; do
        echo "$v $s $load"
    done; done; done | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" | sed "s/^/$1 /" > "$0/$1-$2-$3"' "$work"
    cat "$work"/old-* "$work"/new-* | "$work/new" judge > "$work/tables"
    cat demo/judge-head.md "$work/tables" > RESULTS-modes.md

# Builds today's demo with the core in DIR/src-NAME, as DIR/NAME.
[private]
demo-with dir name:
    #!/usr/bin/env bash
    set -euo pipefail
    src="{{dir}}/src-{{name}}"
    cp -r demo demo-cli "$src/"
    pin=$(sed -n 's/^ *toolchain: \("[^"]*"\).*/\1/p' workspace.blood)
    echo "Workspace { members: [\"core\", \"demo\", \"demo-cli\"], toolchain: $pin }" > "$src/workspace.blood"
    cd "$src/core" && blood pkg lock --offline > /dev/null
    cd .. && blood build --release demo_cli.main -o "{{dir}}/{{name}}"

# The core of a commit, built as DIR/NAME.
[private]
at dir name commit:
    mkdir "{{dir}}/src-{{name}}"
    git archive {{commit}} core | tar x -C "{{dir}}/src-{{name}}"
    just demo-with "{{dir}}" {{name}}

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
    just demo-with "{{dir}}" {{name}}

# Checks what `just split` compares, run by run. Undoing both changes must give the modes of Phase 3. Today's
# core, with `enter_degraded.overload` and `.pressure` at 50 and `recovery_dwell_ns` at 5 s, must give "only latency", or "both" with `gradual_shedding` on too.
split-control:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just at "$work" phase3 021729e
    just variant "$work" neither yes yes
    just variant "$work" latency no yes
    just at "$work" both b20f3bb
    grep -q 'overload: 200, latency: 2000, pressure: 500 },$' core/config.blood
    grep -qx '    pub recovery_dwell_ns: u64 = 2_000_000_000,' core/config.blood
    for v in off on; do
        mkdir "$work/src-$v" && cp -r core "$work/src-$v/"
        sed -i -e 's/overload: 200, latency: 2000, pressure: 500 }/overload: 50, latency: 2000, pressure: 50 }/' \
            -e 's/overload: 300, latency: 4000, pressure: 500 }/overload: 300, latency: 4000, pressure: 300 }/' \
            "$work/src-$v/core/config.blood"
        sed -i 's/recovery_dwell_ns: u64 = 2_000_000_000/recovery_dwell_ns: u64 = 5_000_000_000/' \
            "$work/src-$v/core/config.blood"
    done
    grep -qx '    pub gradual_shedding: bool = false,' core/config.blood
    sed -i 's/pub gradual_shedding: bool = false/pub gradual_shedding: bool = true/' "$work/src-on/core/config.blood"
    for v in off on; do just demo-with "$work" $v; done
    for v in phase3 neither latency both off on; do for s in slower fewer; do for load in 450 850 1200; do
        echo "$v $s $load"
    done; done; done | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" > "$0/$1-$2-$3"' "$work"
    for v in phase3 neither latency both off on; do cat "$work/$v"-* > "$work/all-$v"; done
    for pair in "neither phase3" "off latency" "on both"; do
        read -r a b <<< "$pair"
        cmp "$work/all-$a" "$work/all-$b"
        echo "ok: $a = $b, in $(wc -l < "$work/all-$a") runs"
    done
    if cmp -s "$work/all-off" "$work/all-on"; then echo "error: the setting changes nothing" >&2; exit 1; fi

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

# Judges the first fix for a healthy service, on seeds of its own, and rewrites RESULTS-healthy.md.
healthy:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just at "$work" old ce633a2
    just at "$work" new f88cf73
    for v in old new; do for s in slower fewer; do for load in 500 800 950 1300; do
        echo "$v $s $load"
    done; done; done | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" | sed "s/^/$1 /" > "$0/$1-$2-$3"' "$work"
    cat "$work"/old-* "$work"/new-* | "$work/new" healthy > "$work/tables"
    cat demo/healthy-head.md "$work/tables" > RESULTS-healthy.md

# Judges the second fix, by pressure, on seeds of its own, and rewrites RESULTS-pressure.md. The first
# comparison is with no fix, and is the one that counts. The other is with the first fix.
pressure:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just at "$work" before ce633a2
    just at "$work" lasting f88cf73
    just at "$work" new bcc9f73
    for v in before lasting new; do for s in slower fewer; do for load in 880 960 1100 1350; do
        echo "$v $s $load"
    done; done; done | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" > "$0/$1-$2-$3"' "$work"
    cat "$work"/new-* | sed 's/^/new /' > "$work/all-new"
    for v in before lasting; do
        cat "$work/$v"-* | sed 's/^/old /' | cat - "$work/all-new" | "$work/new" pressure > "$work/tables-$v"
    done
    {
        cat demo/pressure-head.md
        printf '## Against no fix\n\n' && cat "$work/tables-before"
        printf '## Against the first fix\n\n' && cat "$work/tables-lasting"
    } > RESULTS-pressure.md

# Judges a shorter wait in all of Degraded, on seeds of its own, and rewrites RESULTS-recovery.md.
recovery: (recovery-at "67cfe02" "550 820 980 1400" "recovery")

# Judges a shorter wait in Degraded only after Shedding, which is the one in use, and rewrites RESULTS-after.md.
after: (recovery-at "08646b8" "580 840 970 1450" "after")

# Judges the fix for false alarms, on seeds of its own and both kinds of backend. Rewrites RESULTS-alarms.md.
alarms:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just at "$work" old 139a20e
    just at "$work" new 4993c42
    {
        for v in old new; do for s in slower fewer; do for load in 620 780 920 1150; do
            echo "$v $s $load"
        done; done; done
        for v in old new; do for s in shared-slower shared-fewer; do for load in 360 410 460 540; do
            echo "$v $s $load"
        done; done; done
    } | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" | sed "s/^/$1 /" > "$0/$1-$2-$3"' "$work"
    cat "$work"/{old,new}-{slower,fewer}-* | "$work/new" alarms > "$work/tables"
    cat "$work"/{old,new}-shared-* | "$work/new" shared-alarms > "$work/tables-shared"
    {
        cat demo/alarms-head.md
        printf '## Cores that share the work\n\n' && cat "$work/tables-shared"
        printf '## Workers with a queue\n\n' && cat "$work/tables"
    } > RESULTS-alarms.md

# Judges the second fix for false alarms, on seeds of its own and both kinds of backend. Rewrites RESULTS-bursts.md.
bursts:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just at "$work" old 4993c42
    just at "$work" new 04d1747
    {
        for v in old new; do for s in slower fewer; do for load in 640 790 930 1160; do
            echo "$v $s $load"
        done; done; done
        for v in old new; do for s in shared-slower shared-fewer; do for load in 370 420 470 560; do
            echo "$v $s $load"
        done; done; done
    } | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" | sed "s/^/$1 /" > "$0/$1-$2-$3"' "$work"
    cat "$work"/{old,new}-{slower,fewer}-* | "$work/new" bursts > "$work/tables"
    cat "$work"/{old,new}-shared-* | "$work/new" shared-bursts > "$work/tables-shared"
    {
        cat demo/bursts-head.md
        printf '## Cores that share the work\n\n' && cat "$work/tables-shared"
        printf '## Workers with a queue\n\n' && cat "$work/tables"
    } > RESULTS-bursts.md

[private]
recovery-at new loads name:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just at "$work" old e9636f7
    just at "$work" new {{new}}
    for v in old new; do for s in slower fewer; do for load in {{loads}}; do
        echo "$v $s $load"
    done; done; done | xargs -P "$(nproc)" -L 1 bash -c '"$0/$1" raw "$2" "$3" | sed "s/^/$1 /" > "$0/$1-$2-$3"' "$work"
    cat "$work"/old-* "$work"/new-* | "$work/new" {{name}} > "$work/tables"
    cat demo/{{name}}-head.md "$work/tables" > RESULTS-{{name}}.md

# Today's real server with the library of a commit, built as DIR/NAME/real.
[private]
real-at dir name commit:
    #!/usr/bin/env bash
    set -euo pipefail
    src="{{dir}}/src-{{name}}"
    mkdir "$src" "{{dir}}/{{name}}"
    git archive {{commit}} core tasks http | tar x -C "$src"
    cp -r demo demo-cli real workspace.blood package.lock "$src/"
    cd "$src" && blood build --release real.main -o "{{dir}}/{{name}}/real"

# Repeats the experiment with a real HTTP server, sockets and threads, and rewrites RESULTS-real.md and the
# counts in real/runs.txt. Takes 5 minutes; leave the machine alone meanwhile. The numbers differ each time.
real:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just real-at "$work" then e9636f7
    export part=10000 load=900
    # One seed at a time, and all eight settings at once, so that any noise from outside hits them alike.
    for seed in $(seq 911 920); do
        for s in slower fewer; do for entry in 0 1 2 3; do echo "$entry $s $seed"; done; done \
            | xargs -P 8 -L 1 real/one.sh "$work/then"
    done
    cat "$work"/then/counts-* > "$work/all"
    "$work/then/real" report < "$work/all" > "$work/tables"
    cat real/head.md "$work/tables" > RESULTS-real.md
    cp "$work/all" real/runs.txt

# Compares recovery on the real server before and after a shorter wait in all of Degraded, and rewrites
# RESULTS-real-recovery.md and real/recovery-runs.txt. Takes 5 minutes, like `just real`.
real-recovery: (real-recovery-at "67cfe02" "921" "recovery")

# The same for a shorter wait only after Shedding. Rewrites RESULTS-real-after.md and real/after-runs.txt.
real-after: (real-recovery-at "08646b8" "931" "after")

# Repeats the experiment with a backend that needs the processor, and rewrites RESULTS-real-cpu.md and
# real/cpu-runs.txt. Takes 70 minutes on 4 cores, since the server needs three of them and so runs alone.
real-cpu:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    blood build --release real.main -o "$work/real"
    "$work/real" fill "$work/shop.db"
    export part=10000 load=400
    for seed in $(seq 941 950); do
        # In random order, so that a slow spell of the machine doesn't always hit the same limiter.
        for t in queries cores; do
            for n in fixed-20-modes fixed-20-plain gradient-20-modes gradient-20-plain fixed-6-plain fixed-100-plain
            do echo "$n $t $seed"; done
        done | shuf | while read -r run; do real/cpu-one.sh "$work" $run < /dev/null; done
    done
    cat "$work"/counts-* > "$work/all"
    "$work/real" cpu < "$work/all" > "$work/tables"
    cat real/cpu-head.md "$work/tables" > RESULTS-real-cpu.md
    cp "$work/all" real/cpu-runs.txt

# Compares the limiter before and after the fix for false alarms, in front of the backend that needs the
# processor. Rewrites RESULTS-real-alarms.md and real/alarm-runs.txt. Takes 35 minutes on 4 idle cores.
real-alarms:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just real-at "$work" old 139a20e
    just real-at "$work" new 4993c42
    "$work/new/real" fill "$work/new/shop.db"
    cp "$work/new/shop.db" "$work/old/shop.db"
    export part=10000 load=400
    for seed in $(seq 951 960); do
        for n in old-fixed-20-modes new-fixed-20-modes new-fixed-20-plain \
            old-gradient-20-modes new-gradient-20-modes new-gradient-20-plain; do echo "$n"; done \
            | shuf | while read -r n; do
                real/cpu-one.sh "$work/${n%%-*}" "${n#*-}" queries "$seed" < /dev/null
            done
    done
    for v in old new; do cat "$work/$v"/counts-* | sed -E "s/ (fixed|gradient)-/ $v-\1-/"; done > "$work/all"
    "$work/new/real" alarms < "$work/all" > "$work/tables"
    cat real/alarm-head.md "$work/tables" > RESULTS-real-alarms.md
    cp "$work/all" real/alarm-runs.txt

# Compares the limiter before and after the second fix for false alarms, on the backend that needs the
# processor. Rewrites RESULTS-real-bursts.md and real/burst-runs.txt. Takes 35 minutes on 4 idle cores.
real-bursts:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just real-at "$work" old 4993c42
    just real-at "$work" new 04d1747
    "$work/new/real" fill "$work/new/shop.db"
    cp "$work/new/shop.db" "$work/old/shop.db"
    export part=10000 load=400
    for seed in $(seq 961 970); do
        for n in old-fixed-20-modes new-fixed-20-modes new-fixed-20-plain \
            old-gradient-20-modes new-gradient-20-modes new-gradient-20-plain; do echo "$n"; done \
            | shuf | while read -r n; do
                real/cpu-one.sh "$work/${n%%-*}" "${n#*-}" queries "$seed" < /dev/null
            done
    done
    for v in old new; do cat "$work/$v"/counts-* | sed -E "s/ (fixed|gradient)-/ $v-\1-/"; done > "$work/all"
    "$work/new/real" bursts < "$work/all" > "$work/tables"
    cat real/burst-head.md "$work/tables" > RESULTS-real-bursts.md
    cp "$work/all" real/burst-runs.txt

[private]
real-recovery-at new first name:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    just real-at "$work" old e9636f7
    just real-at "$work" new {{new}}
    export part=10000 load=900
    # Old and new at the same time, so that any noise from outside hits them alike.
    for seed in $(seq {{first}} $(({{first}} + 9))); do
        for s in slower fewer; do for entry in 0 2; do for v in old new; do
            echo "$work/$v $entry $s $seed"
        done; done; done | xargs -P 8 -L 1 real/one.sh
    done
    for v in old new; do cat "$work/$v"/counts-* | sed "s/^/$v /"; done > "$work/all"
    "$work/new/real" recovery {{first}} < "$work/all" > "$work/tables"
    cat real/{{name}}-head.md "$work/tables" > RESULTS-real-{{name}}.md
    cp "$work/all" real/{{name}}-runs.txt

# Checks that the results of the real server still follow from the counts that were kept.
real-check:
    #!/usr/bin/env bash
    set -euo pipefail
    work=$(mktemp -d)
    trap 'rm -rf "$work"' EXIT
    blood build --release real.main -o "$work/real" > /dev/null
    cat real/head.md <("$work/real" report < real/runs.txt) | cmp - RESULTS-real.md
    for x in "recovery 921" "after 931"; do
        read -r name first <<< "$x"
        cat "real/$name-head.md" <("$work/real" recovery "$first" < "real/$name-runs.txt") \
            | cmp - "RESULTS-real-$name.md"
    done
    cat real/cpu-head.md <("$work/real" cpu < real/cpu-runs.txt) | cmp - RESULTS-real-cpu.md
    cat real/alarm-head.md <("$work/real" alarms < real/alarm-runs.txt) | cmp - RESULTS-real-alarms.md
    cat real/burst-head.md <("$work/real" bursts < real/burst-runs.txt) | cmp - RESULTS-real-bursts.md
    echo "ok: the results of the real server follow from their counts"
