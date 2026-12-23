#!/bin/bash
# Builds the folder that gets published to duluthnatureschool.org.
# ONLY the files listed here are published. Everything else in this repo
# (docs, scripts, settings, notes, dotfiles) stays unpublished by default.
# To publish a new page, add it to PAGES on purpose. Don't widen a pattern.
#
# Usage: bash scripts/build-site.sh <repo folder> <output folder>
set -euo pipefail
SRC="${1:?repo folder}"; OUT="${2:?output folder}"

PAGES="index.html about.html mornings.html sessions.html summer.html homeschool.html enroll.html fundraising.html gallery.html"
FILES="css/style.css js/main.js CNAME"
PHOTO_TYPES="jpg jpeg png"   # photos in images/, by file type

cd "$SRC"
problems=""
for f in $PAGES $FILES; do
  [ -f "$f" ] || problems="$problems\n  missing listed file: $f"
done
for f in *.html; do
  case " $PAGES " in *" $f "*) ;; *) problems="$problems\n  page not on the publish list: $f (add it to PAGES in scripts/build-site.sh if it should go live)";; esac
done
if [ -n "$problems" ]; then
  printf "Stopped: nothing was built.%b\n" "$problems" >&2
  exit 1
fi

rm -rf "$OUT"; mkdir -p "$OUT"
for f in $PAGES $FILES; do mkdir -p "$OUT/$(dirname "$f")"; cp "$f" "$OUT/$f"; done
count=0
while IFS= read -r -d '' p; do
  ext="${p##*.}"; ext="$(echo "$ext" | tr 'A-Z' 'a-z')"
  case " $PHOTO_TYPES " in *" $ext "*)
    mkdir -p "$OUT/$(dirname "$p")"; cp "$p" "$OUT/$p"; count=$((count+1));;
  esac
done < <(find images -type f -print0)
echo "Built $OUT: $(echo $PAGES | wc -w | tr -d ' ') pages, $(echo $FILES | wc -w | tr -d ' ') other files, $count photos."
