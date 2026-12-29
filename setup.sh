#!/usr/bin/env bash
set -euo pipefail

# BananaDroid 14 Build Environment Setup for Samsung Galaxy Tab S8 Wi-Fi (gts8wifi / SM-X700)
# Installs required host packages, repo tool, git-lfs, and ccache configuration.

ROM_DIR="${ROM_DIR:-$HOME/android/bananadroid}"
CCACHE_SIZE="${CCACHE_SIZE:-50G}"
NON_INTERACTIVE="${NON_INTERACTIVE:-false}"

for arg in "$@"; do
  case "$arg" in
    --non-interactive|-y) NON_INTERACTIVE="true" ;;
    --help|-h)
      echo "Usage: $0 [--non-interactive|-y]"
      echo "Env vars: ROM_DIR (default: ~/android/bananadroid), CCACHE_SIZE (default: 50G)"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [ "${CI:-false}" = "true" ] || [ ! -t 0 ]; then
  NON_INTERACTIVE="true"
fi

echo "=== BananaDroid 14 Build Environment Setup (gts8wifi / SM-X700) ==="
echo "Target ROM directory: $ROM_DIR"
echo "Recommended host specs: Ubuntu 22.04/24.04 LTS, 32GB+ RAM, 300GB+ free SSD space."
echo ""

echo "[1/5] Updating package lists..."
sudo apt-get update

echo "[2/5] Installing Android 14 ROM and GKI 5.10 kernel build dependencies..."
BASE_PACKAGES=(
  bc
  bison
  brotli
  build-essential
  ccache
  cpio
  curl
  flex
  fontconfig
  g++-multilib
  gcc-multilib
  git
  git-core
  git-lfs
  gnupg
  gperf
  imagemagick
  lib32readline-dev
  lib32z1-dev
  libc6-dev-i386
  libelf-dev
  libgl1-mesa-dev
  liblz4-tool
  libncurses-dev
  libssl-dev
  libxml2
  libxml2-utils
  lzip
  lzop
  pngcrush
  python-is-python3
  python3
  rsync
  schedtool
  squashfs-tools
  unzip
  xsltproc
  zip
  zlib1g-dev
  zstd
)

sudo apt-get install -y "${BASE_PACKAGES[@]}"

# Install legacy ncurses5/tinfo5 libraries if available on this Ubuntu release
# (needed by some older prebuilt tools; Ubuntu 24.04 ships libncurses6/libtinfo6)
for compat_pkg in libncurses5 lib32ncurses5-dev libtinfo5; do
  if apt-cache show "$compat_pkg" >/dev/null 2>&1; then
    sudo apt-get install -y "$compat_pkg" || true
  fi
done

git lfs install

echo "[3/5] Installing repo tool into ~/bin/repo..."
mkdir -p "$HOME/bin"
curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
chmod a+x "$HOME/bin/repo"
export PATH="$HOME/bin:$PATH"

if ! grep -Fq 'export PATH="$HOME/bin:$PATH"' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc"
fi

echo "[4/5] Configuring git identity..."
if [ -z "$(git config --global --get user.name || true)" ]; then
  if [ "$NON_INTERACTIVE" = "true" ]; then
    git config --global user.name "${GIT_USER_NAME:-BananaDroid Builder}"
  else
    read -rp "Enter your git user.name: " GIT_USERNAME
    git config --global user.name "${GIT_USERNAME:-BananaDroid Builder}"
  fi
fi

if [ -z "$(git config --global --get user.email || true)" ]; then
  if [ "$NON_INTERACTIVE" = "true" ]; then
    git config --global user.email "${GIT_USER_EMAIL:-builder@localhost}"
  else
    read -rp "Enter your git user.email: " GIT_EMAIL
    git config --global user.email "${GIT_EMAIL:-builder@localhost}"
  fi
fi

echo "[5/5] Configuring ccache ($CCACHE_SIZE) and source workspace..."
if ! grep -Fq 'export USE_CCACHE=1' "$HOME/.bashrc" 2>/dev/null; then
  cat >> "$HOME/.bashrc" <<'EOF'
export USE_CCACHE=1
export CCACHE_EXEC=/usr/bin/ccache
export CCACHE_DIR="$HOME/.ccache"
EOF
fi
export USE_CCACHE=1
export CCACHE_EXEC=/usr/bin/ccache
export CCACHE_DIR="${CCACHE_DIR:-$HOME/.ccache}"
ccache -M "$CCACHE_SIZE"

mkdir -p "$ROM_DIR"

echo ""
echo "Build environment setup complete!"
echo "Next step: run ./init.sh to initialize and sync BananaDroid 14 sources."