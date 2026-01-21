#!/bin/sh
# Automatically install dependencies when lock files change
# Tracks seen hashes to avoid redundant installs when switching between branches

# Find the main git directory (handles both regular repos and worktrees)
if [ -f .git ]; then
    # Worktree: .git is a file pointing to the actual git dir
    GIT_DIR=$(cat .git | sed 's/^gitdir: //')
    # Get the common dir (main repo's .git)
    MAIN_GIT_DIR=$(cd "$GIT_DIR" && git rev-parse --git-common-dir)
else
    # Regular repo: .git is the directory
    MAIN_GIT_DIR=".git"
fi

HASH_DIR="$MAIN_GIT_DIR/.dependency-hashes"

# Check and update bundler dependencies
check_bundler() {
    if [ ! -f "Gemfile.lock" ]; then
        return
    fi

    # Create hash storage directory if needed
    mkdir -p "$HASH_DIR"

    # Build composite hash from Gemfile.lock and Ruby version sources
    COMPOSITE=$(
        cat Gemfile.lock
        [ -f .ruby-version ] && cat .ruby-version
        [ -f .tool-versions ] && grep "^ruby " .tool-versions 2>/dev/null
    )

    CURRENT_HASH=$(echo "$COMPOSITE" | shasum -a 256 | cut -d' ' -f1)

    # Check if we've seen this hash before
    if [ -f "$HASH_DIR/bundler" ] && grep -q "^$CURRENT_HASH$" "$HASH_DIR/bundler"; then
        return
    fi

    # New hash detected - run bundle install
    echo "Dependencies changed, running bundle install..."
    bundle install

    # Store the hash
    echo "$CURRENT_HASH" >> "$HASH_DIR/bundler"
}

# Check and update JavaScript dependencies
check_javascript() {
    # Detect package manager by lock file presence
    LOCK_FILE=""
    PM_NAME=""
    INSTALL_CMD=""

    if [ -f "bun.lockb" ]; then
        LOCK_FILE="bun.lockb"
        PM_NAME="bun"
        INSTALL_CMD="bun install"
    elif [ -f "pnpm-lock.yaml" ]; then
        LOCK_FILE="pnpm-lock.yaml"
        PM_NAME="pnpm"
        INSTALL_CMD="pnpm install"
    elif [ -f "yarn.lock" ]; then
        LOCK_FILE="yarn.lock"
        PM_NAME="yarn"
        INSTALL_CMD="yarn install"
    elif [ -f "package-lock.json" ]; then
        LOCK_FILE="package-lock.json"
        PM_NAME="npm"
        INSTALL_CMD="npm install"
    else
        return
    fi

    # Create hash storage directory if needed
    mkdir -p "$HASH_DIR"

    # Build composite hash from lock file and Node version sources
    COMPOSITE=$(
        cat "$LOCK_FILE"
        [ -f .nvmrc ] && cat .nvmrc
        [ -f .node-version ] && cat .node-version
        [ -f .tool-versions ] && grep "^nodejs " .tool-versions 2>/dev/null
    )

    CURRENT_HASH=$(echo "$COMPOSITE" | shasum -a 256 | cut -d' ' -f1)

    # Check if we've seen this hash before
    if [ -f "$HASH_DIR/javascript" ] && grep -q "^$CURRENT_HASH$" "$HASH_DIR/javascript"; then
        return
    fi

    # New hash detected - run install
    echo "Dependencies changed, running $INSTALL_CMD..."
    $INSTALL_CMD

    # Store the hash
    echo "$CURRENT_HASH" >> "$HASH_DIR/javascript"
}

# Main execution
check_bundler
check_javascript

# Future package managers will be added here:
# check_pip
# etc.
