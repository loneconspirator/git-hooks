#!/bin/sh
# Automatically install dependencies when lock files change
# Tracks seen hashes to avoid redundant installs when switching between branches

HASH_DIR=".git/.dependency-hashes"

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

# Main execution
check_bundler

# Future package managers will be added here:
# check_npm
# check_pip
# etc.
