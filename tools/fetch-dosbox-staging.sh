#!/bin/sh
# Downloads and unpacks the pinned DOSBox Staging release used by Laz-D-Fend.
# DOSBox Staging is not stored in the Git repository (it is a third-party
# binary); local packages and release packages bundle the extracted folder.
set -eu

VERSION=0.83.1
ASSET="dosbox-staging-linux-x86_64-v${VERSION}.tar.xz"
URL="https://github.com/dosbox-staging/dosbox-staging/releases/download/v${VERSION}/${ASSET}"
SHA256="3c7c925e28a5c88ae9f9f1a315ad07d91176b135fbe5f6f240eeee148ed176b0"

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
DEST=${1:-"$ROOT/DOSBoxStaging"}
TMPDIR=${TMPDIR:-/tmp}
ARCHIVE=$(mktemp "$TMPDIR/lazdfend-dosbox-staging.XXXXXX.tar.xz")
trap 'rm -f "$ARCHIVE"' EXIT

echo "Downloading DOSBox Staging $VERSION..."
if command -v curl >/dev/null 2>&1; then
  curl -fL --retry 3 -o "$ARCHIVE" "$URL"
elif command -v wget >/dev/null 2>&1; then
  wget -O "$ARCHIVE" "$URL"
else
  echo "Error: curl or wget is required." >&2
  exit 1
fi

echo "Verifying SHA-256..."
if command -v sha256sum >/dev/null 2>&1; then
  printf '%s  %s\n' "$SHA256" "$ARCHIVE" | sha256sum -c -
elif command -v shasum >/dev/null 2>&1; then
  printf '%s  %s\n' "$SHA256" "$ARCHIVE" | shasum -a 256 -c -
else
  echo "Error: sha256sum or shasum is required." >&2
  exit 1
fi

mkdir -p "$DEST"
echo "Extracting into $DEST..."
tar -xJf "$ARCHIVE" -C "$DEST" --strip-components=1 --no-same-owner

echo "DOSBox Staging $VERSION is ready in: $DEST"
