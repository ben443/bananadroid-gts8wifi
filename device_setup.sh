#!/usr/bin/env bash
set -euo pipefail

# Device-Specific Setup & Port Adaptation Script for Samsung Galaxy Tab S8 Wi-Fi (SM-X700 / gts8wifi)
# Syncs real upstream SM8450/gts8wifi trees and applies all BananaDroid 14 port adaptations.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROM_DIR="${ROM_DIR:-$HOME/android/bananadroid}"
SYNC_JOBS="${SYNC_JOBS:-$(nproc --all)}"
SKIP_SYNC="${SKIP_SYNC:-false}"
SAMSUNG_HW_UPSTREAM="https://github.com/samsung-sm8450-dev/android_hardware_samsung.git"
SAMSUNG_HW_BRANCH="lineage-22.2"

for arg in "$@"; do
  case "$arg" in
    --skip-sync) SKIP_SYNC="true" ;;
    --help|-h)
      echo "Usage: $0 [--skip-sync]"
      echo "Env vars: ROM_DIR (default: ~/android/bananadroid), SYNC_JOBS, SKIP_SYNC"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

export PATH="$HOME/bin:$PATH"

apply_patch_idempotent() {
  local target_dir="$1"
  local patch_file="$2"
  local label="$3"

  if [ ! -d "$target_dir" ]; then
    echo "ERROR: Target directory not found for $label: $target_dir" >&2
    exit 1
  fi

  if git -C "$target_dir" apply --reverse --check "$patch_file" >/dev/null 2>&1; then
    echo "  [skip] $label already applied."
  elif git -C "$target_dir" apply --check "$patch_file" >/dev/null 2>&1; then
    git -C "$target_dir" apply "$patch_file"
    echo "  [ok] Applied $label."
  else
    echo "ERROR: Failed to apply $label ($patch_file) cleanly in $target_dir" >&2
    exit 1
  fi
}

echo "=== Samsung Galaxy Tab S8 Wi-Fi (gts8wifi / SM-X700) BananaDroid 14 Device Setup ==="
echo "Port repo : $SCRIPT_DIR"
echo "ROM dir   : $ROM_DIR"
echo ""

if [ ! -d "$ROM_DIR" ]; then
  echo "ERROR: ROM directory does not exist: $ROM_DIR" >&2
  echo "Run ./init.sh first to initialize the BananaDroid 14 source tree." >&2
  exit 1
fi

cd "$ROM_DIR"

echo "[1/6] Installing local manifest (gts8wifi.xml)..."
mkdir -p .repo/local_manifests
rm -f .repo/local_manifests/gts8.xml
cp "$SCRIPT_DIR/local_manifests/gts8wifi.xml" .repo/local_manifests/gts8wifi.xml

if [ "$SKIP_SYNC" != "true" ]; then
  if ! command -v repo >/dev/null 2>&1; then
    echo "ERROR: 'repo' command not found. Run ./setup.sh first." >&2
    exit 1
  fi
  echo "[2/6] Syncing gts8wifi device, vendor, kernel, modules, devicetrees, and Clang r416183b..."
  repo sync \
    -c \
    -j"$SYNC_JOBS" \
    --force-sync \
    --no-clone-bundle \
    --no-tags \
    --optimized-fetch \
    device/samsung/gts8wifi \
    vendor/samsung/gts8wifi \
    kernel/samsung/sm8450 \
    kernel/samsung/sm8450-devicetrees \
    kernel/samsung/sm8450-modules \
    prebuilts/clang/kernel/linux-x86/clang-r416183b
else
  echo "[2/6] Skipping repo sync (--skip-sync)."
fi

echo "[3/6] Installing BananaDroid 14 device tree port files into device/samsung/gts8wifi..."
DEVICE_DIR="$ROM_DIR/device/samsung/gts8wifi"
if [ ! -d "$DEVICE_DIR" ]; then
  echo "ERROR: $DEVICE_DIR not found. Sync the local manifest first." >&2
  exit 1
fi

cp -v "$SCRIPT_DIR/port/device/samsung/gts8wifi/AndroidProducts.mk" "$DEVICE_DIR/AndroidProducts.mk"
cp -v "$SCRIPT_DIR/port/device/samsung/gts8wifi/banana_gts8wifi.mk" "$DEVICE_DIR/banana_gts8wifi.mk"
cp -v "$SCRIPT_DIR/port/device/samsung/gts8wifi/Android.bp" "$DEVICE_DIR/Android.bp"
cp -v "$SCRIPT_DIR/port/device/samsung/gts8wifi/Android.mk" "$DEVICE_DIR/Android.mk"
cp -v "$SCRIPT_DIR/port/device/samsung/gts8wifi/BoardConfig.mk" "$DEVICE_DIR/BoardConfig.mk"
cp -v "$SCRIPT_DIR/port/device/samsung/gts8wifi/device.mk" "$DEVICE_DIR/device.mk"
rm -f "$DEVICE_DIR/lineage_gts8wifi.mk"

echo "[4/6] Importing Samsung Fingerprint (AIDL V3), S-Pen HAL, SPenActions, and VINTF matrix into hardware/samsung..."
HW_SAMSUNG_DIR="$ROM_DIR/hardware/samsung"
if [ ! -d "$HW_SAMSUNG_DIR" ]; then
  echo "ERROR: $HW_SAMSUNG_DIR not found. Ensure BananaDroid 14 sources are synced." >&2
  exit 1
fi

TMP_HW_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_HW_DIR"' EXIT

git clone --depth=1 -b "$SAMSUNG_HW_BRANCH" "$SAMSUNG_HW_UPSTREAM" "$TMP_HW_DIR/hardware_samsung"

for subdir in aidl/fingerprint aidl/spen interfaces/spen SPenActions vintf; do
  rm -rf "${HW_SAMSUNG_DIR:?}/$subdir"
  mkdir -p "$(dirname "$HW_SAMSUNG_DIR/$subdir")"
  cp -a "$TMP_HW_DIR/hardware_samsung/$subdir" "$HW_SAMSUNG_DIR/$subdir"
done

apply_patch_idempotent \
  "$HW_SAMSUNG_DIR" \
  "$SCRIPT_DIR/port/patches/hardware_samsung_fingerprint_v3.patch" \
  "Samsung Fingerprint AIDL V3 (Android 14)"

echo "[5/6] Patching hardware/qcom-caf/sm8450/audio/pal for TARGET_PROVIDES_LIBAR_PAL opt-out..."
apply_patch_idempotent \
  "$ROM_DIR/hardware/qcom-caf/sm8450/audio/pal" \
  "$SCRIPT_DIR/port/patches/arpal_lx_opt_out.patch" \
  "arpal-lx libar-pal opt-out"

echo "[6/6] Adapting vendor/samsung/gts8wifi Android.bp/gts8wifi-vendor.mk for BananaDroid 14 Soong..."
python3 "$SCRIPT_DIR/scripts/adapt_vendor_bp.py" "$ROM_DIR/vendor/samsung/gts8wifi"

echo ""
echo "=== gts8wifi BananaDroid 14 Device Setup Complete! ==="
echo "Summary of adaptations applied:"
echo "  - Local manifest  : .repo/local_manifests/gts8wifi.xml"
echo "  - Product config  : banana_gts8wifi (SM-X700, Wi-Fi tablet, BananaDroid 14)"
echo "  - Device tree     : BoardConfig.mk, device.mk, Android.bp, Android.mk, AndroidProducts.mk"
echo "  - Hardware HALs   : Samsung Fingerprint (AIDL V3), S-Pen HAL + SPenActions, Samsung VINTF matrix"
echo "  - QCOM Audio PAL  : TARGET_PROVIDES_LIBAR_PAL opt-out for prebuilt vendor libar-pal"
echo "  - Vendor blobs    : Removed A15-only install_symlink blocks (installed via device Android.mk)"
echo ""
echo "Next step: run ./build.sh [--gapps] [--clean|--installclean]"