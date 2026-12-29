#!/usr/bin/env bash
# Installs each package from a tagged Git copy of this folder, as its users would, then builds and runs the
# examples with it. A workspace lets some mistakes through that this doesn't, such as a missing capability.
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export BLOOD_PKG_ALLOW_LOCAL=1
version=$(sed -n 's/^ *version: "\(.*\)"$/\1/p' core/package.blood)

# What is here now, committed or not.
mkdir "$work/repo"
git ls-files -co --exclude-standard -z | xargs -0 tar c | tar x -C "$work/repo"
git -C "$work/repo" init -q
git -C "$work/repo" add -A
git -C "$work/repo" -c user.name=check -c user.email=check@localhost commit -qm check
git -C "$work/repo" tag "v$version"

# Sets the manifest as the README says, with this copy in place of GitHub.
app() {
    mkdir "$work/$1"
    cp "examples/$1.blood" "$work/$1/app.blood"
    sed -n "/^<!-- $1 -->\$/,/^\`\`\`\$/p" README.md | sed '1,3d;$d' \
        | sed "s|https://github.com/aoprisan/pricolici|file://$work/repo|" > "$work/$1/package.blood"
    grep -q "tag: \"v$version\"" "$work/$1/package.blood" || { echo "error: README.md: $1 isn't at v$version" >&2; exit 1; }
    cd "$work/$1"
    { blood pkg lock && blood check --all-errors && blood build app.main -o app; } > log 2>&1 || { cat log; exit 1; }
    cd - > /dev/null
}

app core
"$work/core/app" 2>&1 | diff - <(printf 'done\npermits still out: 0\n')
echo "ok: core"

app tasks
out=$("$work/tasks/app" 2>&1)
[ "$(grep -c '^got page' <<< "$out")" = 6 ] && grep -qx 'permits still out: 0' <<< "$out" || { echo "$out"; exit 1; }
echo "ok: tasks"

app http
"$work/http/app" 2> "$work/out" &
server=$!
trap 'kill "$server" 2> /dev/null || true; rm -rf "$work"' EXIT
for _ in $(seq 100); do [ -s "$work/out" ] && break; sleep 0.05; done
url="http://127.0.0.1:$(head -1 "$work/out")"
[ "$(curl -s --noproxy '*' "$url/checkout")" = sold ]
codes=$(seq 200 | xargs -P 100 -I{} curl -s --noproxy '*' -o /dev/null -w '%{http_code}\n' "$url/browse" | sort -u | paste -sd' ')
[[ " $codes " = *" 200 "* && " 200 503 " = *" $codes "* ]] || { echo "error: unexpected answers: $codes"; exit 1; }
curl -s --noproxy '*' "$url/stop" > /dev/null
wait "$server" || { cat "$work/out"; exit 1; }
grep -qx 'permits still out: 0' "$work/out"
echo "ok: http"
