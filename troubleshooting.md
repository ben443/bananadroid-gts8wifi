# BananaDroid Build Troubleshooting Guide

This guide addresses common issues you might encounter when building BananaDroid ROM for the Samsung Galaxy Tab S8.

## Common Build Errors and Solutions

### Out of Memory Error

**Error:**
```
FAILED: ninja: build stopped: subcommand failed.
ninja failed with: exit status 1
make: *** [build/core/ninja.mk:153: ninja_wrapper] Error 1
```

**Solution:**
Increase your swap space:
```bash
sudo swapoff -a
sudo dd if=/dev/zero of=/swapfile bs=1M count=16384
sudo mkswap /swapfile
sudo swapon /swapfile
```

### Jack Server Issues

**Error:**
```
Jack server out of memory error
```

**Solution:**
Increase Jack server memory:
```bash
export JACK_SERVER_VM_ARGUMENTS="-Dfile.encoding=UTF-8 -XX:+TieredCompilation -Xmx8G"
./prebuilts/sdk/tools/jack-admin kill-server
./prebuilts/sdk/tools/jack-admin start-server
```

### Syncing Errors

**Error:**
```
fatal: Cannot get https://github.com/...
```

**Solution:**
Try syncing with HTTPS instead of git:
```bash
repo init --depth=1 -u https://github.com/bananadroid/android_manifest.git -b 13
repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags
```

### Device Tree Issues

**Error:**
```
device/samsung/gts8/device.mk: No such file or directory
```

**Solution:**
Make sure the device trees are properly synced:
```bash
cd .repo/local_manifests/
cat gts8.xml  # Check if the file looks correct
cd ../../
repo sync -c -j$(nproc --all) --force-sync device/samsung/gts8 device/samsung/sm8450-common
```

### Proprietary Blobs Issues

**Error:**
```
error: vendor/samsung/gts8: No such file or directory
```

**Solution:**
Manually download and extract vendor blobs:
```bash
cd ~/android/bananadroid
git clone https://github.com/TheMuppets/proprietary_vendor_samsung -b lineage-20 vendor/samsung
```

### Build Environment Issues

**Error:**
```
build/soong/ui/build/ninja.go:259: error: ninja failed with: exit status 1
```

**Solution:**
Try cleaning and restarting:
```bash
rm -rf out/
source build/envsetup.sh
lunch banana_gts8-userdebug
make clean
make clobber
make banana -j$(nproc --all)
```

### SELinux Policy Issues

**Error:**
```
sepolicy_compile failed
```

**Solution:**
Check SELinux policy files for errors:
```bash
cd device/samsung/sm8450-common/sepolicy
# Check for syntax errors in .te files
```

### Device Specific Issues

If you encounter device-specific issues, you might need to adapt the device tree for BananaDroid:

1. Compare the LineageOS device tree with BananaDroid requirements
2. Check if there are any patches needed for compatibility
3. Ask for help in BananaDroid or LineageOS forums/Telegram groups

## Performance Optimization

If the build is too slow:

1. Increase the number of jobs (adjust based on your CPU cores):
   ```bash
   make banana -j8
   ```

2. Use ccache more efficiently:
   ```bash
   export USE_CCACHE=1
   export CCACHE_EXEC=/usr/bin/ccache
   ccache -M 100G  # Adjust size based on available disk space
   ```

3. Consider using a faster storage device for your build directory

## When All Else Fails

If you've tried everything and still can't get the build to work:

1. Check the official BananaDroid Telegram group for support
2. Look for similar issues on XDA forums
3. Consider trying a different branch or version
4. Try using a prebuilt kernel if kernel compilation is failing