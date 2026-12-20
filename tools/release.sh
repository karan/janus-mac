#!/bin/zsh
# Publishes a Mac release from the CodeFloe repo: builds and packages locally (dmg for first installs, zip for in-app
# updates), tags v<ui/VERSION> with the release notes, and pushes the tag to origin (CodeFloe). CodeFloe CI triggers the
# macOS build on GitHub Actions, which signs/packages and publishes the release on both CodeFloe and the GitHub fork.
#   tools/release.sh notes.md      (release notes in Markdown; bump ui/VERSION first)
set -e
M=${0:A:h:h}
NOTES=${1:?usage: tools/release.sh <notes.md>}
[[ -f "$NOTES" ]] || { echo "notes file not found: $NOTES" >&2; exit 1; }
VERSION=$(tr -d '[:space:]' < "$M/ui/VERSION")
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "invalid ui/VERSION: $VERSION" >&2; exit 1; }
[ -z "$(git -C "$M" status --porcelain)" ] || { echo "commit or stash your changes first" >&2; exit 1; }
git -C "$M" rev-parse -q --verify "refs/tags/v$VERSION" >/dev/null && { echo "v$VERSION already exists" >&2; exit 1; }

"$M/tools/package.sh"
OUT="$M/build.noindex/dist"
echo "Built $OUT/Janus-$VERSION.dmg and Janus-$VERSION.zip"

git -C "$M" tag -a "v$VERSION" -F "$NOTES"
git -C "$M" push origin "v$VERSION"
echo "Pushed v$VERSION to CodeFloe; CI will build and publish the release."
echo "GitHub mirror: https://github.com/karan/janus-mac/releases/tag/v$VERSION"
echo "CodeFloe: https://codefloe.com/karan/janus-mac/releases/tag/v$VERSION"
