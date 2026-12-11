#!/usr/bin/env bash
# Copies the It Takes Two profile into a Peanuts Native checkout.
#
#   ./scripts/apply-profile.sh <peanuts checkout> [upstream ref]
#
# The checkout is a clone of https://github.com/igawa6/peanuts-native (optionally at
# PINNED_COMMIT). The script only writes the profile and the catalog row; it never touches engine
# files, so `git status` in the checkout stays readable.
set -euo pipefail

HERE=$(cd "$(dirname "$0")/.." && pwd)
DEST=${1:?usage: apply-profile.sh <peanuts checkout> [upstream ref]}
REF=${2:-}
TITLE=010092A0172E4000

[ -d "$DEST/.git" ] || { echo "[RED] $DEST is not a git checkout" >&2; exit 1; }
[ -f "$DEST/dm/games/README.md" ] || { echo "[RED] $DEST does not look like peanuts-native" >&2; exit 1; }

if [ -n "$REF" ]; then
  git -C "$DEST" fetch --depth=1 origin "$REF"
  git -C "$DEST" checkout --detach FETCH_HEAD
fi

mkdir -p "$DEST/dm/games/$TITLE" "$DEST/peanuts/kits/games"
cp "$HERE/profile/dm/games/$TITLE/game.tsv" "$DEST/dm/games/$TITLE/game.tsv"
cp "$HERE/profile/dm/games/$TITLE/README.md" "$DEST/dm/games/$TITLE/README.md"

# The catalog row: only for a pull request, not needed to build (nxGames reads the profile).
if ! grep -q "^$TITLE" "$DEST/peanuts/games.tsv"; then
  printf '%s\n' "$(cat "$HERE/profile/peanuts/games.tsv.row")" >> "$DEST/peanuts/games.tsv"
  echo "peanuts/games.tsv: row added"
fi
if [ ! -f "$DEST/peanuts/kits/games/$TITLE.tsv" ]; then
  cp "$HERE/profile/peanuts/kits/games/$TITLE.tsv" "$DEST/peanuts/kits/games/$TITLE.tsv"
  echo "peanuts/kits/games/$TITLE.tsv: added"
fi

echo
echo "profile in place:"
git -C "$DEST" status --short -- "dm/games/$TITLE" "peanuts/games.tsv" "peanuts/kits/games/$TITLE.tsv"
echo
echo "next:"
echo "  cd $DEST/android/app"
echo "  ./gradlew assembleDebug -PnxGames=$TITLE -PnxPackStage=<ondevice stage>/stage"
echo "or: ./scripts/build-apk.sh $DEST"
