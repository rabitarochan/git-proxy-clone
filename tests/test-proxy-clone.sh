#!/bin/sh
set -eu

# Test script for git-proxy-clone
# Runs in a temporary directory to avoid polluting the working tree

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CMD="$SCRIPT_DIR/../git-proxy-clone"

PASS=0
FAIL=0

pass() {
    PASS=$((PASS + 1))
    echo "  PASS: $1"
}

fail() {
    FAIL=$((FAIL + 1))
    echo "  FAIL: $1"
}

assert_eq() {
    if [ "$1" = "$2" ]; then
        pass "$3"
    else
        fail "$3 (expected '$2', got '$1')"
    fi
}

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

# ---------------------------------------------------------------------------
echo "=== Test: --help exits with 0 ==="
if "$CMD" --help >/dev/null 2>&1; then
    pass "--help exits 0"
else
    fail "--help exits 0"
fi

# ---------------------------------------------------------------------------
echo "=== Test: missing URL exits with error ==="
if "$CMD" 2>/dev/null; then
    fail "missing URL should fail"
else
    pass "missing URL exits non-zero"
fi

# ---------------------------------------------------------------------------
echo "=== Test: --proxy without value exits with error ==="
if "$CMD" --proxy 2>/dev/null; then
    fail "--proxy without value should fail"
else
    pass "--proxy without value exits non-zero"
fi

# ---------------------------------------------------------------------------
echo "=== Test: clone without proxy (direct connection) ==="
# Use a local bare repo to avoid network dependency
bare_repo="$TMPDIR/bare.git"
git init --bare "$bare_repo" >/dev/null 2>&1

clone_dir="$TMPDIR/clone-no-proxy"
"$CMD" "$bare_repo" "$clone_dir"

if [ -d "$clone_dir/.git" ]; then
    pass "clone created .git directory"
else
    fail "clone created .git directory"
fi

# Verify no proxy config is saved
if git -C "$clone_dir" config remote.origin.proxy 2>/dev/null; then
    fail "no proxy config should be set"
else
    pass "no proxy config is set"
fi

# ---------------------------------------------------------------------------
echo "=== Test: clone with proxy setting ==="
clone_dir_proxy="$TMPDIR/clone-with-proxy"
# Clone from local bare repo (proxy doesn't matter for local protocol,
# but we verify the config is saved correctly)
"$CMD" --proxy "proxy.example.com:8080" "$bare_repo" "$clone_dir_proxy"

if [ -d "$clone_dir_proxy/.git" ]; then
    pass "clone with proxy created .git directory"
else
    fail "clone with proxy created .git directory"
fi

saved_proxy="$(git -C "$clone_dir_proxy" config remote.origin.proxy)"
assert_eq "$saved_proxy" "http://proxy.example.com:8080" "proxy config saved correctly"

# ---------------------------------------------------------------------------
echo "=== Test: directory auto-detection from URL ==="
cd "$TMPDIR"
# Create a bare repo with a .git suffix name
bare_repo2="$TMPDIR/myrepo.git"
git init --bare "$bare_repo2" >/dev/null 2>&1

"$CMD" "$bare_repo2"

if [ -d "$TMPDIR/myrepo/.git" ]; then
    pass "auto-detected directory name from URL"
else
    fail "auto-detected directory name from URL"
fi

# ---------------------------------------------------------------------------
echo "=== Test: -x shorthand for --proxy ==="
clone_dir_short="$TMPDIR/clone-short"
"$CMD" -x "proxy2.example.com:3128" "$bare_repo" "$clone_dir_short"

saved_proxy2="$(git -C "$clone_dir_short" config remote.origin.proxy)"
assert_eq "$saved_proxy2" "http://proxy2.example.com:3128" "-x shorthand works"

# ---------------------------------------------------------------------------
echo ""
echo "Results: $PASS passed, $FAIL failed"
if [ "$FAIL" -gt 0 ]; then
    exit 1
fi
