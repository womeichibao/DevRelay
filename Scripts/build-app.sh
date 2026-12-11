#!/bin/bash
set -euo pipefail

source_directory="$(cd "$(dirname "$0")/.." && pwd)"
configuration="${1:-release}"
case "$configuration" in
  release|debug) ;;
  *) echo "Usage: $0 [release|debug]" >&2; exit 2 ;;
esac

swift build --package-path "$source_directory" -c "$configuration"
binary_directory="$(swift build --package-path "$source_directory" -c "$configuration" --show-bin-path)"
mkdir -p "$source_directory/dist"
staging="$(mktemp -d "$source_directory/dist/.bundle.XXXXXX")"
trap 'rm -rf "$staging"' EXIT

bundle="$staging/DevRelay.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources"
install -m 0644 "$source_directory/Scripts/Info.plist" "$bundle/Contents/Info.plist"
install -m 0755 "$binary_directory/DevRelay" "$bundle/Contents/MacOS/DevRelay"
ditto "$source_directory/Sources/DevRelay/Resources" "$bundle/Contents/Resources"
/usr/bin/codesign --sign - --force "$bundle"

target="$source_directory/dist/DevRelay.app"
if [[ -d "$target" ]]; then mv "$target" "$staging/previous.app"; fi
if ! mv "$bundle" "$target"; then
  if [[ -d "$staging/previous.app" ]]; then mv "$staging/previous.app" "$target"; fi
  exit 1
fi
printf '%s\n' "$target"
