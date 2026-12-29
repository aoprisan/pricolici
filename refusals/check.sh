#!/usr/bin/env bash
# Compiles each file here as a separate package that depends on pricolici and pricolici_tasks, and expects the error code
# on its first line. `blood test` can't express "this must not compile".
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/core" "$work/tasks" "$work/app"
for f in core/*.blood tasks/*.blood; do
    case $f in *_tests.blood | */package.blood) ;; *) cp "$f" "$work/$f" ;; esac
done
pin=$(sed -n 's/^ *toolchain: \("[^"]*"\).*/\1/p' workspace.blood)
echo "Workspace { members: [\"core\", \"tasks\", \"app\"], toolchain: $pin }" > "$work/workspace.blood"
echo 'Package { name: "pricolici", caps: [] }' > "$work/core/package.blood"
deps='Dep { name: "pricolici", caps: [] }'
echo "Package { name: \"pricolici_tasks\", caps: [], deps: [$deps] }" > "$work/tasks/package.blood"
deps="$deps, Dep { name: \"pricolici_tasks\", caps: [] }"
echo "Package { name: \"app\", caps: [], deps: [$deps] }" > "$work/app/package.blood"

bad=0
for f in refusals/*.blood; do
    want=$(sed -n '1s|^// expect: ||p' "$f")
    cp "$f" "$work/app/app.blood"
    if out=$(cd "$work" && blood check --all-errors 2>&1); then got=ok
    else got=$(grep -oE 'rejected [a-z_:]+[a-z]' <<<"$out" | cut -d' ' -f2 | sort -u | paste -sd' '); fi
    if [ -n "$want" ] && [ "$got" = "$want" ]; then
        echo "ok: $(basename "$f" .blood): $got"
    else
        echo "FAIL: $f: expected ${want:-an expect line}, got ${got:-no code}"
        echo "$out"
        bad=1
    fi
    if [ "${1:-}" = "$(basename "$f" .blood)" ]; then echo "$out"; fi
done
exit $bad
