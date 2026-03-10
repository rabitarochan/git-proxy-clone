#!/bin/sh
set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
EXEC_PATH="$(git --exec-path)"

echo "Installing git-proxy-clone to $EXEC_PATH ..."
cp "$SCRIPT_DIR/git-proxy-clone" "$EXEC_PATH/git-proxy-clone"
chmod +x "$EXEC_PATH/git-proxy-clone"
echo "Done. You can now use 'git proxy-clone'."
