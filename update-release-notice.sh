#!/usr/bin/env bash
# Puts the LICENSE and NOTICE.txt of this repository into a copy of the published release zip.
# Called by .github/workflows/release-notice.yml. The new zip is work/new/<zip>. It uploads nothing.
#
# Usage: update-release-notice.sh <zip name> <release tag> <owner/repository>
set -euo pipefail
ZIP="$1"; TAG="$2"; REPO="$3"

rm -rf work
mkdir -p work/old work/new work/text work/a work/b
if [ -n "${OLD_ZIP:-}" ]; then cp "$OLD_ZIP" "work/old/$ZIP"; else
  gh release download "$TAG" --pattern "$ZIP" --dir work/old --repo "$REPO"
fi
cp "work/old/$ZIP" "work/new/$ZIP"

# Windows line endings, so that every editor on Windows shows the files correctly
sed 's/\r$//; s/$/\r/' LICENSE > work/text/LICENSE.txt
sed 's/\r$//; s/$/\r/' NOTICE.txt > work/text/NOTICE.txt

unzip -q "work/old/$ZIP" -d work/a
if cmp -s work/a/NOTICE.txt work/text/NOTICE.txt && cmp -s work/a/LICENSE.txt work/text/LICENSE.txt; then
  echo "The release zip already has these files."
  echo "changed=no" >> "${GITHUB_OUTPUT:-/dev/null}"
  exit 0
fi
zip -q -j -X "work/new/$ZIP" work/text/LICENSE.txt work/text/NOTICE.txt

# Everything else must be the same
unzip -q "work/new/$ZIP" -d work/b
diff <(cd work/a && ls) <(cd work/b && ls)
for f in work/a/*; do
  n="$(basename "$f")"
  case "$n" in LICENSE.txt|NOTICE.txt) continue ;; esac
  cmp "$f" "work/b/$n"
done
cmp work/b/NOTICE.txt work/text/NOTICE.txt
echo "The new zip is ready. Only LICENSE.txt and NOTICE.txt can be different."
echo "changed=yes" >> "${GITHUB_OUTPUT:-/dev/null}"
