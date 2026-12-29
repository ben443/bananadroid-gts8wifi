#!/usr/bin/env bash
set -euo pipefail

# BananaDroid 14 Build Script for Samsung Galaxy Tab S8 Wi-Fi (SM-X700 / gts8wifi)

ROM_DIR="${ROM_DIR:-$HOME/android/bananadroid}"
DEVICE="gts8wifi"
BUILD_VARIANT="${BUILD_VARIANT:-userdebug}"
BANANA_BUILD_TYPE="${BANANA_BUILD_TYPE:-UNOFFICIAL}"
WITH_GAPPS="${WITH_GAPPS:-false}"
CLEAN_MODE="${CLEAN_MODE:-none}"
BUILD_TARGET="${BUILD_TARGET:-banana}"
BUILD_JOBS="${BUILD_JOBS:-$(nproc --all)}"

usage() {
  cat <<EOF
Usage: $0 [options]

Options:
  --gapps                Build with GApps (sets WITH_GAPPS=true)
  --vanilla              Build Vanilla without GApps (default)
  --clean                Run 'm clean' before building
  --installclean         Run 'm installclean' before building
  --variant <type>       Build variant: user, userdebug (default), eng
  --build-type <type>    UNOFFICIAL (default) or OFFICIAL
  --target <target>      Make target: banana (default), bootimage, recoveryimage, vendorbootimage
  -j, --jobs <N>         Parallel build jobs (default: nproc = $BUILD_JOBS)
  -h, --help             Show this help message

Environment variables:
  ROM_DIR                Path to BananaDroid source tree (default: ~/android/bananadroid)
  USE_CCACHE             Enable ccache (default: 1)
  CCACHE_EXEC            Path to ccache binary (default: /usr/bin/ccache)
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --gapps) WITH_GAPPS="true"; shift ;;
    --vanilla) WITH_GAPPS="false"; shift ;;
    --clean) CLEAN_MODE="clean"; shift ;;
    --installclean) CLEAN_MODE="installclean"; shift ;;
    --variant)
      [ $# -ge 2 ] || { echo "ERROR: --variant requires an argument" >&2; exit 1; }
      BUILD_VARIANT="$2"; shift 2 ;;
    --build-type)
      [ $# -ge 2 ] || { echo "ERROR: --build-type requires an argument" >&2; exit 1; }
      BANANA_BUILD_TYPE="$2"; shift 2 ;;
    --target)
      [ $# -ge 2 ] || { echo "ERROR: --target requires an argument" >&2; exit 1; }
      BUILD_TARGET="$2"; shift 2 ;;
    -j|--jobs)
      [ $# -ge 2 ] || { echo "ERROR: $1 requires an argument" >&2; exit 1; }
      BUILD_JOBS="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

case "$BUILD_VARIANT" in
  user|userdebug|eng) ;;
  *) echo "ERROR: Invalid build variant '$BUILD_VARIANT' (expected: user, userdebug, eng)" >&2; exit 1 ;;
esac

if [ ! -f "$ROM_DIR/build/envsetup.sh" ]; then
  echo "ERROR: BananaDroid build/envsetup.sh not found in $ROM_DIR" >&2
  echo "Run ./init.sh and ./device_setup.sh first." >&2
  exit 1
fi

if [ ! -f "$ROM_DIR/device/samsung/$DEVICE/banana_${DEVICE}.mk" ]; then
  echo "ERROR: device/samsung/$DEVICE/banana_${DEVICE}.mk not found." >&2
  echo "Run ./device_setup.sh first." >&2
  exit 1
fi

echo "=== Starting BananaDroid 14 Build ==="
echo "Device      : $DEVICE (Samsung Galaxy Tab S8 Wi-Fi / SM-X700)"
echo "Lunch combo : banana_${DEVICE}-${BUILD_VARIANT}"
echo "Target      : $BUILD_TARGET"
echo "Build type  : $BANANA_BUILD_TYPE"
echo "Edition     : $([ "$WITH_GAPPS" = "true" ] && echo "GApps" || echo "Vanilla")"
echo "Clean mode  : $CLEAN_MODE"
echo "Jobs        : $BUILD_JOBS"
echo "ROM dir     : $ROM_DIR"
echo ""

cd "$ROM_DIR"

export USE_CCACHE="${USE_CCACHE:-1}"
export CCACHE_EXEC="${CCACHE_EXEC:-/usr/bin/ccache}"
export WITH_GAPPS
export BANANA_BUILD_TYPE

# AOSP build/envsetup.sh and lunch reference unset variables internally
set +u
# shellcheck disable=SC1091
source build/envsetup.sh
lunch "banana_${DEVICE}-${BUILD_VARIANT}"
set -u

case "$CLEAN_MODE" in
  clean)
    echo "Cleaning build output directory..."
    m clean
    ;;
  installclean)
    echo "Running installclean..."
    m installclean
    ;;
  none)
    ;;
esac

echo "Compiling BananaDroid 14 (m ${BUILD_TARGET} -j${BUILD_JOBS})..."
m "$BUILD_TARGET" -j"$BUILD_JOBS"

if [ -n "${OUT_DIR_COMMON_BASE:-}" ]; then
  OUT_DIR_PRODUCT="$OUT_DIR_COMMON_BASE/$(basename "$ROM_DIR")/target/product/$DEVICE"
else
  OUT_DIR_PRODUCT="$ROM_DIR/out/target/product/$DEVICE"
fi
echo ""
echo "=== Build completed successfully! ==="
echo "Output directory: $OUT_DIR_PRODUCT"
echo ""
echo "Generated flashing artifacts:"
for artifact in \
  "$OUT_DIR_PRODUCT"/BananaDroid-*.zip \
  "$OUT_DIR_PRODUCT"/BananaDroid-*.zip.md5sum \
  "$OUT_DIR_PRODUCT/boot.img" \
  "$OUT_DIR_PRODUCT/vendor_boot.img" \
  "$OUT_DIR_PRODUCT/dtbo.img" \
  "$OUT_DIR_PRODUCT/recovery.img" \
  "$OUT_DIR_PRODUCT/vbmeta.img"; do
  if [ -f "$artifact" ]; then
    ls -lh "$artifact"
  fi
done