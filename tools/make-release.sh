#!/usr/bin/env bash
#
# Builds and publishes a new Laz-D-Fend release on GitHub.
#
# Usage:
#   tools/make-release.sh <version>
#
# The version in ProgramUpdateCheckUnit.pas (LazDFendVersion) and the
# [<version>] section in CHANGELOG.md must already be committed and pushed
# to main (the section may be written as "## [Unreleased]" -> rename it to
# the version before running).
#
# Prerequisites:
#   - clean git working tree on main, synced with origin/main
#   - lazbuild (Lazarus/FPC), gh CLI authenticated with push access
#   - DOSBoxStaging/ (fetch with tools/fetch-dosbox-staging.sh)
#   - dist/Win64/DOSBoxStaging/ (Windows DOSBox Staging runtime)
#   - local Lazarus copy in ~/lazwin/lazarus for Win64 cross-build
#     (set SKIP_WIN64=1 to reuse the existing bin/Win64/LazDFend.exe)
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

usage() {
  echo "Usage: $(basename "$0") <version>" >&2
  echo "Example: $(basename "$0") 0.2.0" >&2
  exit 1
}

[[ $# -eq 1 ]] || usage
VERSION="${1#v}"
if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Invalid version: $VERSION (expected MAJOR.MINOR.PATCH)" >&2
  exit 1
fi
TAG="v$VERSION"

fail() { echo "ERROR: $*" >&2; exit 1; }

command -v git >/dev/null || fail "git not found"
command -v gh >/dev/null || fail "gh CLI not found"
command -v lazbuild >/dev/null || fail "lazbuild not found"
command -v python3 >/dev/null || fail "python3 not found"
command -v zip >/dev/null || fail "zip not found"
command -v tar >/dev/null || fail "tar not found"

if [[ -n "$(git status --porcelain)" ]]; then
  fail "working tree is not clean; commit or stash changes first"
fi
BRANCH="$(git rev-parse --abbrev-ref HEAD)"
[[ "$BRANCH" == "main" ]] || fail "must be on branch main (currently: $BRANCH)"

CODE_VERSION="$(sed -n "s/^  LazDFendVersion = '\([^']*\)';.*/\1/p" ProgramUpdateCheckUnit.pas | head -n1)"
[[ "$CODE_VERSION" == "$VERSION" ]] || fail "LazDFendVersion in ProgramUpdateCheckUnit.pas is '$CODE_VERSION', expected '$VERSION'"

if git rev-parse -q --verify "refs/tags/$TAG" >/dev/null; then
  fail "tag $TAG already exists"
fi

REMOTE_HEAD="$(git ls-remote origin refs/heads/main | awk '{print $1}')"
LOCAL_HEAD="$(git rev-parse HEAD)"
[[ "$REMOTE_HEAD" == "$LOCAL_HEAD" ]] || fail "main is not pushed to origin/main; push first"
if git ls-remote --exit-code --tags origin "refs/tags/$TAG" >/dev/null 2>&1; then
  fail "tag $TAG already exists on origin"
fi

gh auth status >/dev/null 2>&1 || fail "gh is not authenticated"
[[ -d DOSBoxStaging ]] || fail "DOSBoxStaging/ not found; run tools/fetch-dosbox-staging.sh first"
[[ -d dist/Win64/DOSBoxStaging ]] || fail "dist/Win64/DOSBoxStaging/ not found (Windows DOSBox Staging runtime)"

WORK="$(mktemp -d /tmp/lazdfend-release.XXXXXX)"
trap 'rm -rf "$WORK"' EXIT

# Release notes are taken from the version's CHANGELOG.md section.
python3 - "$VERSION" > "$WORK/release-notes.md" <<'PY'
import re, sys
version = sys.argv[1]
with open('CHANGELOG.md', encoding='utf-8') as f:
    lines = f.read().splitlines()
start = None
pat = re.compile(r'^## \[' + re.escape(version) + r'\]')
for i, line in enumerate(lines):
    if pat.match(line):
        start = i + 1
        break
if start is None:
    sys.exit(f"CHANGELOG.md: section for version {version} not found")
end = len(lines)
for i in range(start, len(lines)):
    if lines[i].startswith('## ['):
        end = i
        break
body = '\n'.join(lines[start:end]).strip()
if not body:
    sys.exit(f"CHANGELOG.md: section for version {version} is empty")
print(f"# Laz-D-Fend {version}\n")
print(body)
print("\n## Downloads\n")
print(f"- `Laz-D-Fend-{version}-linux-x86_64.tar.gz` (Linux x86_64, bundled DOSBox Staging 0.83.1)")
print(f"- `Laz-D-Fend-{version}-win64-portable.zip` (Windows x64 portable, bundled DOSBox Staging 0.83.1)")
print("- `version.txt` (update check feed)")
print("- `SHA256SUMS.txt` (package checksums)")
PY

if [[ -d /usr/lib/fpc/3.2.2 ]]; then
  export PATH="/usr/lib/fpc/3.2.2:$PATH"
fi

echo "==> Building Linux release"
lazbuild -B LazDFend.lpi

if [[ "${SKIP_WIN64:-0}" == "1" ]]; then
  echo "==> Skipping Win64 build (SKIP_WIN64=1)"
else
  echo "==> Building Win64 release"
  LAZWIN="${LAZWIN_DIR:-$HOME/lazwin}"
  if [[ ! -d "$LAZWIN/lazarus" ]]; then
    LAZARUS_SRC="${LAZARUS_SRC:-/usr/share/lazarus/4.8.0}"
    [[ -d "$LAZARUS_SRC" ]] || fail "Lazarus source not found at $LAZARUS_SRC"
    mkdir -p "$LAZWIN"
    cp -a "$LAZARUS_SRC/." "$LAZWIN/lazarus/"
  fi
  mkdir -p "$LAZWIN/config" "$LAZWIN/empty-scp"
  lazbuild --lazarusdir="$LAZWIN/lazarus" \
    --pcp="$LAZWIN/config" --scp="$LAZWIN/empty-scp" \
    --bm=Win64 LazDFend.lpi
fi

[[ -x bin/Linux/LazDFend ]] || fail "bin/Linux/LazDFend was not built"
[[ -f bin/Win64/LazDFend.exe ]] || fail "bin/Win64/LazDFend.exe was not built"

echo "==> Packaging release archives"
STAGE_LIN="$WORK/Laz-D-Fend-$VERSION-linux-x86_64"
STAGE_WIN="$WORK/Laz-D-Fend-$VERSION-win64-portable"
mkdir -p "$STAGE_LIN" "$STAGE_WIN"

RUNTIME_DIRS=(Lang IconSets IconLibrary Help DOSBoxLang AutoSetup Templates Resources)
DOCS=(LICENSE README.md README.sr.md CHANGELOG.md THIRD_PARTY_NOTICES.md THIRD_PARTY_NOTICES.sr.md Links.txt SearchLinks.txt)

for d in "${RUNTIME_DIRS[@]}"; do
  cp -a "$d" "$STAGE_LIN/"
  cp -a "$d" "$STAGE_WIN/"
done
for f in "${DOCS[@]}"; do
  cp -a "$f" "$STAGE_LIN/"
  cp -a "$f" "$STAGE_WIN/"
done

cp -a bin/Linux/LazDFend "$STAGE_LIN/"
cp -a DOSBoxStaging "$STAGE_LIN/"
cp -a bin/Win64/LazDFend.exe "$STAGE_WIN/"
cp -a dist/Win64/DOSBoxStaging "$STAGE_WIN/"

tar -C "$WORK" -czf "$WORK/Laz-D-Fend-$VERSION-linux-x86_64.tar.gz" \
  "Laz-D-Fend-$VERSION-linux-x86_64"
(cd "$WORK" && zip -qr "Laz-D-Fend-$VERSION-win64-portable.zip" \
  "Laz-D-Fend-$VERSION-win64-portable")
printf '%s\n' "$VERSION" > "$WORK/version.txt"
(cd "$WORK" && sha256sum "Laz-D-Fend-$VERSION-linux-x86_64.tar.gz" \
  "Laz-D-Fend-$VERSION-win64-portable.zip" > SHA256SUMS.txt)

echo "==> Tagging $TAG and publishing GitHub release"
git tag -a "$TAG" -m "Laz-D-Fend $VERSION"
git push origin "$TAG"

gh release create "$TAG" \
  "$WORK/Laz-D-Fend-$VERSION-linux-x86_64.tar.gz" \
  "$WORK/Laz-D-Fend-$VERSION-win64-portable.zip" \
  "$WORK/version.txt" \
  "$WORK/SHA256SUMS.txt" \
  --title "Laz-D-Fend $VERSION" \
  --notes-file "$WORK/release-notes.md"

echo "==> Release published: https://github.com/dalibor31/Laz-D-Fend/releases/tag/$TAG"
