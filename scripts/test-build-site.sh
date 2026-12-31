#!/bin/bash
# Tests for scripts/build-site.sh (the publish allowlist). Run: bash scripts/test-build-site.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
fail=0
ok()  { echo "  ok   $1"; }
bad() { echo "  FAIL $1"; fail=1; }

# 1. A real build of this repo publishes the site and nothing private.
OUT="$T/out1"
if bash "$ROOT/scripts/build-site.sh" "$ROOT" "$OUT" >/dev/null 2>&1; then ok "build succeeds"; else bad "build succeeds"; fi
for f in index.html summer.html sessions.html gallery.html css/style.css js/main.js CNAME images/summer-toad.jpg; do
  [ -f "$OUT/$f" ] && ok "publishes $f" || bad "publishes $f"
done
for f in .gitignore .claude .git .github scripts docs CLAUDE.md README.md .playwright-mcp; do
  [ -e "$OUT/$f" ] && bad "keeps $f private" || ok "keeps $f private"
done
n_src=$(cd "$ROOT/images" && find . -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) | wc -l)
n_out=$(cd "$OUT/images" 2>/dev/null && find . -type f | wc -l)
[ "$n_src" -eq "${n_out:-0}" ] && ok "all $n_src photos published" || bad "photos published ($n_out of $n_src)"

# 2. Unlisted files in a copy of the repo are never published.
C="$T/copy"; mkdir -p "$C"; (cd "$ROOT" && git ls-files -z | xargs -0 -I{} rsync -R "{}" "$C/") 2>/dev/null
echo secret > "$C/images/notes.md"; echo x > "$C/js/debug.log"; echo x > "$C/css/old.txt"; echo x > "$C/.env"
bash "$ROOT/scripts/build-site.sh" "$C" "$T/out2" >/dev/null 2>&1
for f in images/notes.md js/debug.log css/old.txt .env; do
  [ -e "$T/out2/$f" ] && bad "unlisted $f not published" || ok "unlisted $f not published"
done

# 3. A new page at the top level stops the build until it is added to the list on purpose.
echo '<html></html>' > "$C/draft.html"
if bash "$ROOT/scripts/build-site.sh" "$C" "$T/out3" >"$T/msg" 2>&1; then bad "unlisted page stops the build"; else
  grep -q "draft.html" "$T/msg" && ok "unlisted page stops the build, naming draft.html" || bad "stop message names draft.html"; fi
rm "$C/draft.html"

# 4. A listed page that has gone missing stops the build.
rm "$C/about.html"
if bash "$ROOT/scripts/build-site.sh" "$C" "$T/out4" >"$T/msg" 2>&1; then bad "missing listed page stops the build"; else
  grep -q "about.html" "$T/msg" && ok "missing listed page stops the build, naming about.html" || bad "stop message names about.html"; fi

[ $fail -eq 0 ] && echo "ALL PASS" || { echo "SOME FAILED"; exit 1; }
