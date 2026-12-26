#!/usr/bin/env bash
set -euo pipefail

# Base-10 rollover versioning in VERSION and metadata.desktop:
#   0.0.0 -> ... -> 0.0.9 -> 0.1.0 -> ... -> 0.1.9 -> 0.2.0 -> ... -> 0.9.9 -> 1.0.0

REPO_ROOT="$(git rev-parse --show-toplevel)"
VERSION_FILE="$REPO_ROOT/VERSION"
META_FILE="$REPO_ROOT/metadata.desktop"

if [[ -f "$VERSION_FILE" ]]; then
    CUR="$(tr -d '[:space:]' < "$VERSION_FILE")"
else
    CUR="0.0.0"
fi

IFS='.' read -r MAJOR MINOR PATCH <<< "$CUR"
MAJOR="${MAJOR:-0}"
MINOR="${MINOR:-0}"
PATCH="${PATCH:-0}"

PATCH=$((PATCH + 1))
if (( PATCH >= 10 )); then
    PATCH=0
    MINOR=$((MINOR + 1))
    if (( MINOR >= 10 )); then
        MINOR=0
        MAJOR=$((MAJOR + 1))
    fi
fi

NEXT="${MAJOR}.${MINOR}.${PATCH}"
echo "$NEXT" > "$VERSION_FILE"

if [[ -f "$META_FILE" ]]; then
    if grep -q "^Version=" "$META_FILE"; then
        sed -i "s|^Version=.*|Version=${NEXT}|" "$META_FILE"
    else
        echo "Version=${NEXT}" >> "$META_FILE"
    fi
fi

echo "Bumped version: $CUR -> $NEXT"
