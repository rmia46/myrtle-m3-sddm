#!/usr/bin/env bash
set -euo pipefail

# Installs a pre-commit hook that automatically increments VERSION (LSB)
# and metadata.desktop on every commit.

REPO_ROOT="$(git rev-parse --show-toplevel)"
HOOK="$REPO_ROOT/.git/hooks/pre-commit"

cat > "$HOOK" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

# Skip auto-bump when amending or when NO_BUMP=1 is set
if [[ "${NO_BUMP:-0}" == "1" ]]; then
    exit 0
fi

REPO_ROOT="$(git rev-parse --show-toplevel)"
"$REPO_ROOT/scripts/bump-version.sh"
git add "$REPO_ROOT/VERSION" "$REPO_ROOT/metadata.desktop"
EOF

chmod +x "$HOOK"
echo "Installed pre-commit auto-version hook at $HOOK"
