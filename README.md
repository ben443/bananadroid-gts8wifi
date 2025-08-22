# BananaDroid ROM Build Guide for Samsung Galaxy Tab S8 (SM8450)

This guide provides instructions for setting up a build environment and compiling BananaDroid Android ROM for the Samsung Galaxy Tab S8 (Snapdragon 8 Gen 1/SM8450).

## Device Information

- **Device**: Samsung Galaxy Tab S8
- **Codename**: gts8
- **Platform**: SM8450 (Snapdragon 8 Gen 1)

## Prerequisites

- A Linux system (Ubuntu 20.04 LTS recommended)
- At least 200GB of free disk space
- At least 16GB RAM (32GB recommended)
- A good internet connection
- Basic knowledge of Linux commands

## System Requirements

- Ubuntu 20.04 LTS or newer
- At least 16GB RAM (32GB recommended)
- At least 200GB free disk space
- Multicore CPU (8+ cores recommended)
- Fast internet connection

## Setup Build Environment

The `setup.sh` script in this repository will install all necessary packages and dependencies required for building BananaDroid.

```bash
chmod +x setup.sh
./setup.sh
```

## Initialize Repository

The `init.sh` script will initialize the BananaDroid repository and download the source code.

```bash
chmod +x init.sh
./init.sh
```

## Device-Specific Setup

After initializing the repository, you need to download and set up the device-specific files for the Samsung Galaxy Tab S8.

```bash
chmod +x device_setup.sh
./device_setup.sh
```

## Building the ROM

The `build.sh` script will start the build process for BananaDroid ROM.

```bash
chmod +x build.sh
./build.sh
```

The build process may take several hours depending on your system specifications.

## Output Files

After a successful build, you will find the ROM files in:
```
out/target/product/gts8/
```

The main files you need for flashing are:
- `BananaDroid-<version>-Official-gts8-<date>.zip` - The ROM package
- `boot.img` - Boot image
- `recovery.img` - Recovery image

## Flashing Instructions

1. Boot your device into download mode
2. Flash the ROM using ODIN or a custom recovery like TWRP
3. For detailed flashing instructions, refer to XDA forums or Samsung-specific guides

## Troubleshooting

If you encounter build errors:

1. Check the error logs in the terminal output
2. Make sure all dependencies are installed correctly
3. Ensure you have enough disk space and RAM
4. Check for any missing device-specific files

## Notes

- This is an unofficial build guide
- BananaDroid is a custom ROM and not affiliated with Samsung
- Flash custom ROMs at your own risk - it may void your warranty
- Always back up your data before flashing custom ROMs

## Credits

- BananaDroid Team
- LineageOS Team
- Samsung Open Source Community
- All contributors to the Android Open Source Project