#!/usr/bin/env bash
set -euo pipefail

# Increments the patch (LSB) number in VERSION (0.0.x -> 0.0.x+1)
# and updates Version= in metadata.desktop.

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

NEXT="${MAJOR}.${MINOR}.$((PATCH + 1))"
echo "$NEXT" > "$VERSION_FILE"

if [[ -f "$META_FILE" ]]; then
    if grep -q "^Version=" "$META_FILE"; then
        sed -i "s|^Version=.*|Version=${NEXT}|" "$META_FILE"
    else
        echo "Version=${NEXT}" >> "$META_FILE"
    fi
fi

echo "Bumped version: $CUR -> $NEXT"
