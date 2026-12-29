#!/usr/bin/env bash
set -euo pipefail

# BananaDroid 14 Repository Initialization Script for gts8wifi (SM-X700)
# Initializes and syncs the BananaDroid 14 ROM source tree.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_DIR="${ROM_DIR:-$HOME/android/bananadroid}"
BANANA_MANIFEST_URL="${BANANA_MANIFEST_URL:-https://github.com/bananadroid/android_manifest.git}"
BANANA_BRANCH="${BANANA_BRANCH:-14}"
REPO_GROUPS="${REPO_GROUPS:-default,-darwin,-cts,-pixel-extra}"
SLIM_SYNC="${SLIM_SYNC:-true}"
SYNC_JOBS="${SYNC_JOBS:-$(nproc --all)}"
CCACHE_SIZE="${CCACHE_SIZE:-50G}"

for arg in "$@"; do
  case "$arg" in
    --slim) SLIM_SYNC="true" ;;
    --full) SLIM_SYNC="false" ;;
    --help|-h)
      echo "Usage: $0 [--slim|--full]"
      echo "Env vars: ROM_DIR, BANANA_BRANCH (default: 14), REPO_GROUPS, SLIM_SYNC (default: true), SYNC_JOBS, CCACHE_SIZE"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

export PATH="$HOME/bin:$PATH"

if ! command -v repo >/dev/null 2>&1; then
  echo "ERROR: 'repo' command not found. Run ./setup.sh first." >&2
  exit 1
fi

echo "=== Initializing BananaDroid $BANANA_BRANCH Source Tree ==="
echo "Directory : $ROM_DIR"
echo "Manifest  : $BANANA_MANIFEST_URL (branch: $BANANA_BRANCH)"
echo "Groups    : $REPO_GROUPS"
echo "Slim sync : $SLIM_SYNC"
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

mkdir -p .repo/local_manifests
if [ "$SLIM_SYNC" = "true" ] && [ -f "$SCRIPT_DIR/local_manifests/slim.xml" ]; then
  echo "Installing local_manifests/slim.xml to skip unused SoC/board trees..."
  cp "$SCRIPT_DIR/local_manifests/slim.xml" .repo/local_manifests/slim.xml
else
  rm -f .repo/local_manifests/slim.xml
fi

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
if command -v ccache >/dev/null 2>&1 && [ "${USE_CCACHE:-1}" != "0" ]; then
  ccache -M "$CCACHE_SIZE"
fi

echo ""
echo "BananaDroid $BANANA_BRANCH initialization complete!"
echo "Next step: run ./device_setup.sh to sync and adapt gts8wifi (SM-X700) trees."