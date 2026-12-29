# BananaDroid 14 Troubleshooting Guide (`gts8wifi`)

Common build and porting errors for Samsung Galaxy Tab S8 Wi-Fi (`SM-X700` / `gts8wifi`) on BananaDroid 14, and how to resolve them.

## Build Errors

### Out of Memory (OOM) During Soong / Metalava / R8 Linking

**Symptoms:**
```text
FAILED: ninja: build stopped: subcommand failed.
Killed
```

**Solution:**
1. Add at least 16–32 GB of swap space:
   ```bash
   sudo fallocate -l 32G /swapfile
   sudo chmod 600 /swapfile
   sudo mkswap /swapfile
   sudo swapon /swapfile
   ```
2. Reduce parallel jobs and cap Java heap usage:
   ```bash
   export _JAVA_OPTIONS="-Xmx6g"
   ./build.sh -j4
   ```

### `unrecognized module type "install_symlink"`

**Cause:** Upstream `device/samsung/gts8wifi` and `vendor/samsung/gts8wifi` (`lineage-22.2`) use the Android 15 Soong `install_symlink` module type, which does not exist in BananaDroid 14 (`android-14.0.0_r25`).

**Solution:** Re-run `./device_setup.sh --skip-sync` (or `python3 scripts/adapt_vendor_bp.py ~/android/bananadroid/vendor/samsung/gts8wifi`). All required symlinks are installed via [`port/device/samsung/gts8wifi/Android.mk`](port/device/samsung/gts8wifi/Android.mk).

### Duplicate `libar-pal` or `vendor.qti.hardware.pal@1.0-impl` Target

**Cause:** `vendor/samsung/gts8wifi` ships Samsung's prebuilt `libar-pal`, which collides with `hardware/qcom-caf/sm8450/audio/pal` unless the `TARGET_PROVIDES_LIBAR_PAL` opt-out patch is applied.

**Solution:** Ensure [`port/patches/arpal_lx_opt_out.patch`](port/patches/arpal_lx_opt_out.patch) is applied in `~/android/bananadroid/hardware/qcom-caf/sm8450/audio/pal` (handled automatically by `./device_setup.sh`).

### `android.hardware.biometrics.fingerprint-V4-ndk` Not Found

**Cause:** BananaDroid 14 (`android-14.0.0_r25`) ships Fingerprint AIDL up to V3, whereas `samsung-sm8450-dev/android_hardware_samsung` (`lineage-22.2`) targets V4.

**Solution:** Ensure [`port/patches/hardware_samsung_fingerprint_v3.patch`](port/patches/hardware_samsung_fingerprint_v3.patch) is applied in `~/android/bananadroid/hardware/samsung` (handled automatically by `./device_setup.sh`).

### Missing Kernel Clang Toolchain (`clang-r416183b`)

**Symptoms:**
```text
prebuilts/clang/kernel/linux-x86/clang-r416183b/bin/clang: No such file or directory
```

**Solution:** Verify `local_manifests/gts8wifi.xml` is installed in `~/android/bananadroid/.repo/local_manifests/gts8wifi.xml` and sync the toolchain:
```bash
cd ~/android/bananadroid
repo sync -c --force-sync prebuilts/clang/kernel/linux-x86/clang-r416183b
```

### `lunch banana_gts8wifi-userdebug` Not Found

**Cause:** `device/samsung/gts8wifi/AndroidProducts.mk` still points to `lineage_gts8wifi.mk` instead of `banana_gts8wifi.mk`.

**Solution:** Run `./device_setup.sh --skip-sync` to install the BananaDroid 14 `AndroidProducts.mk` and `banana_gts8wifi.mk`.

### Missing `libncurses5` / `libtinfo5` on Ubuntu 24.04

**Cause:** Ubuntu 24.04 removed `libncurses5` from default repositories. Most AOSP 14 tools do not require it, and `setup.sh` installs `libncurses-dev` cleanly. If an older prebuilt binary complains about `libncurses.so.5` or `libtinfo.so.5`, you can symlink the system `libncurses.so.6` / `libtinfo.so.6` or install the Ubuntu 22.04 `libncurses5` `.deb` package.

### `repo sync` Network or Git LFS Errors

**Solution:**
```bash
git lfs install
cd ~/android/bananadroid
repo sync -c -j4 --force-sync --no-clone-bundle --no-tags --optimized-fetch --fail-fast
```

## Flashing / Boot Issues

### Device Bootloops or Fails to Boot After Flashing

1. Confirm your tablet is **SM-X700 (`gts8wifi`)** and was updated to **OneUI 7.0 (Android 15)** firmware before flashing.
2. Confirm disabled `vbmeta` was flashed via Odin.
3. Confirm you performed **Format Data** (not just Wipe Data) in recovery when coming from stock OneUI or another ROM.
4. Capture `adb logcat` or recovery `/sys/fs/pstore/console-ramoops-0` to inspect kernel/init failures.