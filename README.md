# BananaDroid 14 Port for Samsung Galaxy Tab S8 Wi-Fi (`gts8wifi`)

Complete BananaDroid 14 (Android 14 / `Uli`) port, local manifest, compatibility patches, and build scripts for the **Samsung Galaxy Tab S8 Wi-Fi (SM-X700)**.

## Device Information

| Property | Value |
| --- | --- |
| **Device** | Samsung Galaxy Tab S8 Wi-Fi |
| **Model** | `SM-X700` |
| **Codename** | `gts8wifi` |
| **Platform / Board** | Qualcomm Snapdragon 8 Gen 1 (`SM8450` / `taro`) |
| **Kernel** | Linux 5.10 GKI (`kernel/samsung/sm8450` + external modules) |
| **Target ROM** | BananaDroid 14 (`bananadroid/android_manifest`, branch `14`) |
| **Required Stock Firmware** | OneUI 7.0 (Android 15) base firmware on device before flashing |

## What This Port Includes

- **[`local_manifests/gts8wifi.xml`](local_manifests/gts8wifi.xml)** — Real upstream repositories from `samsung-sm8450-dev` (device tree, OneUI 7 vendor blobs, SM8450 GKI 5.10 kernel, devicetrees, external modules) and LineageOS `clang-r416183b`.
- **[`port/device/samsung/gts8wifi/`](port/device/samsung/gts8wifi/)** — BananaDroid 14 device-tree adaptation:
  - `AndroidProducts.mk` & `banana_gts8wifi.mk` (`banana_gts8wifi` Wi-Fi tablet target inheriting `full_base.mk` and `vendor/banana/config/common.mk`, with Android 14 `PRODUCT_BUILD_PROP_OVERRIDES` and `BUILD_FINGERPRINT`)
  - `BoardConfig.mk` (BananaDroid 14 `BoardConfigReservedSize.mk`, `device_framework_matrix.xml`, `TARGET_HEALTH_CHARGING_CONTROL_CHARGING_PATH`, `hardware/google/pixel-sepolicy/power-libperfmgr`, `SYSTEM_EXT_*_SEPOLICY_DIRS`)
  - `device.mk` (cleaned of LineageOS 22.2 / A15-only references while keeping S-Pen, Fingerprint, Quad Speakers, Display, Wi-Fi, Bluetooth, and Charging Control)
  - `Android.bp` & `Android.mk` (replaces A15-only `install_symlink` and `mkdir` Soong modules with Android 14 `ALL_DEFAULT_INSTALLED_MODULES` rules for vendor mountpoints, RFS symlinks, WLAN symlinks, and Adreno EGL symlinks)
- **[`port/patches/hardware_samsung_fingerprint_v3.patch`](port/patches/hardware_samsung_fingerprint_v3.patch)** — Downgrades Samsung's Fingerprint AIDL HAL from V4 (Android 15) to V3 (Android 14) while retaining BananaDroid 14's native Android 14 Samsung Health, Sensors, and Vibrator HALs and importing S-Pen HAL + `SPenActions`.
- **[`port/patches/arpal_lx_opt_out.patch`](port/patches/arpal_lx_opt_out.patch)** — Adds `TARGET_PROVIDES_LIBAR_PAL` opt-out to `hardware/qcom-caf/sm8450/audio/pal` so prebuilt vendor `libar-pal` does not collide with source builds.
- **[`scripts/adapt_vendor_bp.py`](scripts/adapt_vendor_bp.py)** — Idempotently strips Android 15-only `install_symlink` blocks from `vendor/samsung/gts8wifi/Android.bp` and `gts8wifi-vendor.mk`.

## System Requirements

- **OS**: Ubuntu 22.04 LTS or Ubuntu 24.04 LTS (64-bit)
- **RAM**: 32 GB recommended (16 GB minimum + 16–32 GB swap)
- **Disk Space**: 300+ GB free on SSD/NVMe (sources + out + ccache)
- **CPU**: 8+ cores recommended

## Quick Start

### 1. Set Up Build Environment

```bash
chmod +x setup.sh init.sh device_setup.sh build.sh
./setup.sh
source ~/.bashrc
```

### 2. Initialize & Sync BananaDroid 14 Source

```bash
./init.sh
```

> Override the workspace location with `ROM_DIR=/path/to/bananadroid ./init.sh`.

### 3. Sync `gts8wifi` Trees & Apply Port Adaptations

```bash
./device_setup.sh
```

> To re-apply port files and patches without re-syncing, run `./device_setup.sh --skip-sync`.

### 4. Build BananaDroid 14

```bash
# Vanilla build (default)
./build.sh

# GApps build
./build.sh --gapps

# Clean GApps userdebug build with custom job count
./build.sh --gapps --clean -j16
```

## GitHub Actions Build Workflow

A dedicated manual workflow is provided in [`.github/workflows/build-rom.yml`](.github/workflows/build-rom.yml) (**Actions → Build BananaDroid 14 ROM (gts8wifi) → Run workflow**):

- **Runner (`runner`)**: Defaults to `ubuntu-24.04` (automatically cleans ~45 GB of unused runner SDKs, picks `/mnt` if larger, and provisions swap), or set to a larger GitHub runner label / `self-hosted` (**recommended for full `banana` ROM builds**, which need ~200+ GB disk and 32 GB RAM).
- **Edition (`edition`)**: `vanilla` or `gapps`.
- **Target (`build_target`)**: `banana` (full ROM ZIP), `bootimage`, `recoveryimage`, or `vendorbootimage`.
- **Publishing (`upload_release`)**: Automatically generates `SHA256SUMS.txt`, splits any >1.95 GiB ZIP to stay under GitHub's 2 GiB asset limit, uploads Actions artifacts, and creates a GitHub Release.

## Output Files

After a successful build, artifacts are located in:

```text
~/android/bananadroid/out/target/product/gts8wifi/
```

Key flashing files:
- `BananaDroid-Uli-gts8wifi-UNOFFICIAL-<YYYYMMDD>-<Vanilla|GApps>.zip` (and `.md5sum`)
- `boot.img`
- `vendor_boot.img`
- `dtbo.img`
- `recovery.img`
- `vbmeta.img`

## Flashing Instructions (`SM-X700` / `gts8wifi`)

> **Warning**: Unlocking the bootloader and flashing custom ROMs erases user data and permanently trips Samsung Knox. Back up your data first. Do **not** flash `gts8wifi` (`SM-X700`) builds onto cellular `gts8` (`SM-X706B`) or Tab S8+/Ultra models.

1. Ensure the tablet is updated to **OneUI 7.0 (Android 15)** stock firmware with an unlocked bootloader.
2. Boot into **Download Mode** and flash a disabled `vbmeta` and a compatible custom recovery (TWRP / OrangeFox for `gts8wifi`) via Odin / Heimdall if not already installed.
3. Boot directly into recovery (hold Volume Up + Power while connected via USB).
4. Format data (**Wipe → Format Data → type `yes`**) when migrating from stock OneUI or another ROM.
5. Flash the `BananaDroid-*.zip` package (via ADB sideload or internal storage/SD card).
6. Reboot to system.

## Additional Guides

- [Tips and Tricks](tips_and_tricks.md) — ccache tuning, partial syncs, kernel/overlay customization, and ADB debugging.
- [Troubleshooting](troubleshooting.md) — solutions for common Android 14 / Soong / SM8450 build errors.

## Credits

- **BananaDroid Team** — ROM source & platform
- **samsung-sm8450-dev / tarkzim & gts8wifi contributors** — Upstream Galaxy Tab S8 Wi-Fi device tree, kernel, modules, and proprietary blobs
- **LineageOS Team** — QCOM CAF HALs, Samsung HAL base, and kernel Clang toolchain