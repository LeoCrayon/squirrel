#!/bin/sh
# Run by verify-kit's mac-build / mac-test before xcodebuild ($1 = build | test).
# A branch is built in verify-kit's own checkout, which has the tracked files only, so
# the prebuilt librime, Sparkle and the schema data are linked from the main folder.
set -e
[ "$VERIFY_SRC_DIR" = "$VERIFY_MAIN_DIR" ] && exit 0

for path in lib bin Frameworks librime data/plum data/opencc; do
  src="$VERIFY_MAIN_DIR/$path"
  if [ ! -d "$src" ]; then
    echo "verify-prepare: $src is missing; run 'make deps' in the main folder first" >&2
    exit 1
  fi
  if [ ! -e "$path" ]; then
    ln -s "$src" "$path"
  elif [ ! -L "$path" ]; then
    # The folder is tracked (lib/.placeholder, the empty librime submodule): link what it lacks.
    for entry in "$src"/*; do
      name="$(basename "$entry")"
      [ -e "$path/$name" ] || ln -s "$entry" "$path/$name"
    done
  fi
done
