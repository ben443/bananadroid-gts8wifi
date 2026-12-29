#!/usr/bin/env bash
set -euo pipefail

# BananaDroid 14 Repository Initialization Script for gts8wifi (SM-X700)
# Initializes and syncs the BananaDroid 14 ROM source tree.

ROM_DIR="${ROM_DIR:-$HOME/android/bananadroid}"
BANANA_MANIFEST_URL="${BANANA_MANIFEST_URL:-https://github.com/bananadroid/android_manifest.git}"
BANANA_BRANCH="${BANANA_BRANCH:-14}"
REPO_GROUPS="${REPO_GROUPS:-default,-darwin,-cts}"
SYNC_JOBS="${SYNC_JOBS:-$(nproc --all)}"
CCACHE_SIZE="${CCACHE_SIZE:-50G}"

export PATH="$HOME/bin:$PATH"

if ! command -v repo >/dev/null 2>&1; then
  echo "ERROR: 'repo' command not found. Run ./setup.sh first." >&2
  exit 1
fi

echo "=== Initializing BananaDroid $BANANA_BRANCH Source Tree ==="
echo "Directory : $ROM_DIR"
echo "Manifest  : $BANANA_MANIFEST_URL (branch: $BANANA_BRANCH)"
echo "Groups    : $REPO_GROUPS"
echo "Sync jobs : $SYNC_JOBS"
echo ""

mkdir -p "$ROM_DIR"
cd "$ROM_DIR"

echo "[1/3] Running repo init..."
repo init \
  -u "$BANANA_MANIFEST_URL" \
  -b "$BANANA_BRANCH" \
  -g "$REPO_GROUPS" \
  --git-lfs \
  --depth=1

echo "[2/3] Syncing BananaDroid $BANANA_BRANCH source code (this may take a while)..."
repo sync \
  -c \
  -j"$SYNC_JOBS" \
  --force-sync \
  --no-clone-bundle \
  --no-tags \
  --optimized-fetch \
  --prune

echo "[3/3] Configuring ccache ($CCACHE_SIZE)..."
if command -v ccache >/dev/null 2>&1; then
  ccache -M "$CCACHE_SIZE"
fi

echo ""
echo "BananaDroid $BANANA_BRANCH initialization complete!"
echo "Next step: run ./device_setup.sh to sync and adapt gts8wifi (SM-X700) trees."