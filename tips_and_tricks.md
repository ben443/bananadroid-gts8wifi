# BananaDroid 14 Build Tips and Tricks (`gts8wifi`)

Optimization tips, customization workflows, and debugging commands for building BananaDroid 14 on the Samsung Galaxy Tab S8 Wi-Fi (`SM-X700` / `gts8wifi`).

## Build Optimization

### 1. Configure `ccache` Effectively

```bash
export USE_CCACHE=1
export CCACHE_EXEC=/usr/bin/ccache
export CCACHE_DIR="$HOME/.ccache"
ccache -M 75G   # 50G–100G recommended depending on available SSD space
```

### 2. Tune Parallelism for Available RAM

- **32 GB+ RAM**: `./build.sh -j$(nproc --all)`
- **16 GB RAM (+ 16–32 GB swap)**: `./build.sh -j4` (limits concurrent Soong/Clang/R8 memory spikes)

### 3. Fast Incremental / Dirty Rebuilds

When iterating on device tree files or port patches:

```bash
# Re-apply port files and patches without re-running full repo sync
./device_setup.sh --skip-sync

# Perform an installclean rebuild (fast, clears staged partition images only)
./build.sh --installclean
```

### 4. Sync Only Device-Specific Projects

```bash
cd ~/android/bananadroid
repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags \
  device/samsung/gts8wifi \
  vendor/samsung/gts8wifi \
  kernel/samsung/sm8450 \
  kernel/samsung/sm8450-devicetrees \
  kernel/samsung/sm8450-modules
```

## Customization

### Toggle Vanilla vs. GApps Builds

BananaDroid 14 uses `WITH_GAPPS` to switch between Vanilla and GApps editions:

```bash
./build.sh --vanilla   # WITH_GAPPS=false (default)
./build.sh --gapps     # WITH_GAPPS=true
```

### Device Overlays & Product Flags

- Edit [`port/device/samsung/gts8wifi/banana_gts8wifi.mk`](port/device/samsung/gts8wifi/banana_gts8wifi.mk) for BananaDroid product flags (`TARGET_ENABLE_BLUR`, `TARGET_BOOT_ANIMATION_RES`, `TARGET_EXCLUDE_MATLOG`, `TARGET_EXCLUDE_INNERTUNE`).
- Device resource overlays live in `~/android/bananadroid/device/samsung/gts8wifi/overlay/` and `overlay-lineage/`.

### Building Individual Images

From inside `~/android/bananadroid` after running `source build/envsetup.sh && lunch banana_gts8wifi-userdebug`:

```bash
m bootimage        # Build boot.img (GKI 5.10 kernel)
m vendorbootimage  # Build vendor_boot.img (ramdisk + vendor_boot modules)
m recoveryimage    # Build recovery.img
m vendorimage      # Build vendor.img
```

## Device Debugging

### Capture Boot / Runtime Logs via ADB

```bash
adb logcat -b all > logcat.txt
adb shell dmesg > dmesg.txt
adb shell dmesg | grep -i "avc: denied" > selinux_denials.txt
```

### Verify Hardware & HAL Status on Device

```bash
adb shell lshal
adb shell dumpsys SurfaceFlinger
adb shell getprop ro.banana.version
adb shell getprop ro.product.device
```

## Community Resources

- **BananaDroid**: https://github.com/bananadroid
- **gts8wifi Upstream Trees**: https://github.com/samsung-sm8450-dev
- **XDA Samsung Galaxy Tab S8 Forums**: https://xdaforums.com/c/samsung-galaxy-tab-s8-s8-s8-ultra.12571/