#!/usr/bin/env bash
# Downloads the Heroicons listed in tool/icons.txt, validates them, installs
# them under assets/icons/heroicons/ and regenerates lib/core/design/k_icons.g.dart.
# Downloads land in a fresh temp dir first; nothing is copied unless every
# file passes validation.
set -euo pipefail

cd "$(dirname "$0")/.."

TAG=v2.1.5
BASE="https://raw.githubusercontent.com/tailwindlabs/heroicons/$TAG"
DEST=assets/icons/heroicons
CATALOG=ios/Runner/Assets.xcassets/TabIcons
TAB_ICONS=(home list-bullet chart-pie cog-6-tooth plus)

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

# Every download is HTTPS-only, including redirects.
CURL=(curl -fsSL --proto '=https' --proto-redir '=https' --connect-timeout 10 --max-time 30 --retry 3)
MAX_BYTES=16384

names=()
while IFS= read -r name || [ -n "$name" ]; do
  [ -z "$name" ] && continue
  if [[ ! "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
    echo "invalid icon name in tool/icons.txt: $name" >&2
    exit 1
  fi
  names+=("$name")
done < tool/icons.txt

for name in "${names[@]}"; do
  # -f: a misspelled name returns 404 and fails the script.
  "${CURL[@]}" "$BASE/optimized/24/outline/$name.svg" -o "$tmp/$name.svg"
  if ! head -c 4 "$tmp/$name.svg" | grep -q '^<svg'; then
    echo "not an SVG: $name" >&2
    exit 1
  fi
  if [ "$(wc -c < "$tmp/$name.svg")" -gt "$MAX_BYTES" ]; then
    echo "SVG over $MAX_BYTES bytes: $name" >&2
    exit 1
  fi
  # Plain path-only icons: no scripts, links, embedded HTML or event handlers.
  if grep -Eiq '<script|href=|foreignObject|[[:space:]]on[a-z]+=' "$tmp/$name.svg"; then
    echo "forbidden content in SVG: $name" >&2
    exit 1
  fi
done
"${CURL[@]}" "$BASE/LICENSE" -o "$tmp/LICENSE"
grep -q 'MIT License' "$tmp/LICENSE" || { echo "unexpected LICENSE" >&2; exit 1; }

# Pin the bytes, not just the tag: tool/icons.sha256 lists every SVG and the
# LICENSE. Run `shasum -a 256 assets/icons/heroicons/*` after an intentional
# bump (new tag or icon) and commit the result.
sums="$PWD/tool/icons.sha256"
if [ "$(wc -l < "$sums")" -ne $((${#names[@]} + 1)) ]; then
  echo "tool/icons.sha256 must list every icon in tool/icons.txt plus LICENSE" >&2
  exit 1
fi
(cd "$tmp" && shasum -a 256 -c "$sums") >/dev/null || {
  echo "icon checksums differ from tool/icons.sha256" >&2
  exit 1
}

mkdir -p "$DEST"
rm -f "$DEST"/*.svg
for name in "${names[@]}"; do
  cp "$tmp/$name.svg" "$DEST/$name.svg"
done
cp "$tmp/LICENSE" "$DEST/LICENSE"

# The native tab bar loads images by name from the asset catalog.
mkdir -p "$CATALOG"
cat > "$CATALOG/Contents.json" <<JSON
{
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
JSON
for name in "${TAB_ICONS[@]}"; do
  set_dir="$CATALOG/$name.imageset"
  mkdir -p "$set_dir"
  cp "$tmp/$name.svg" "$set_dir/$name.svg"
  cat > "$set_dir/Contents.json" <<JSON
{
  "images" : [
    {
      "filename" : "$name.svg",
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  },
  "properties" : {
    "preserves-vector-representation" : true,
    "template-rendering-intent" : "template"
  }
}
JSON
done

fvm dart run tool/gen_icons.dart
