# BananaDroid Build Tips and Tricks

This document provides tips and tricks to optimize your BananaDroid build process and customize the ROM for Samsung Galaxy Tab S8.

## Build Optimization

### Speed Up Build Time

1. **Use ccache effectively**
   ```bash
   export USE_CCACHE=1
   export CCACHE_EXEC=/usr/bin/ccache
   ccache -M 100G  # Adjust size based on available disk space
   ```

2. **Optimize number of jobs**
   ```bash
   # Use the optimal number of jobs (cores + 1)
   make banana -j$(nproc --all)
   ```

3. **Use a fast SSD**
   Building on an SSD rather than HDD can reduce build time significantly.

4. **Increase RAM or swap space**
   More RAM means less swapping to disk, which speeds up the build process.

5. **Use a ramdisk for temporary files**
   ```bash
   mkdir -p /tmp/ramdisk
   sudo mount -t tmpfs -o size=20G tmpfs /tmp/ramdisk
   export OUT_DIR=/tmp/ramdisk/out
   ```

### Reduce Download Size

1. **Shallow clone**
   ```bash
   repo init -u https://github.com/bananadroid/android_manifest.git -b 13 --depth=1
   ```

2. **Sync specific projects**
   ```bash
   repo sync device/samsung/gts8 device/samsung/sm8450-common kernel/samsung/sm8450
   ```

3. **Skip unnecessary projects**
   Edit your local manifest to exclude projects you don't need.

## Customization

### Add Custom Features

1. **Custom Boot Animation**
   - Place your custom bootanimation.zip in:
     ```
     vendor/banana/prebuilt/common/bootanimation/
     ```

2. **Custom System Apps**
   - Add your apps to:
     ```
     vendor/banana/prebuilt/common/app/
     ```

3. **Custom Settings**
   - Modify overlay files in:
     ```
     device/samsung/gts8/overlay/
     ```

4. **Custom Kernel Features**
   - Edit kernel configuration:
     ```bash
     cd kernel/samsung/sm8450
     make menuconfig
     ```

### Device-Specific Optimizations

1. **CPU Governor Settings**
   Create a file in `device/samsung/gts8/rootdir/etc/init.gts8.rc`:
   ```
   on boot
       # Set CPU governor to performance
       write /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor performance
   ```

2. **Display Tweaks**
   Create an overlay for framework-res:
   ```xml
   <resources>
       <integer name="config_screenBrightnessSettingDefault">128</integer>
       <bool name="config_animateScreenLights">true</bool>
   </resources>
   ```

## Testing and Debugging

### ADB Debugging

1. **Enable ADB logging**
   ```bash
   adb logcat > logcat.txt
   ```

2. **Check for errors in dmesg**
   ```bash
   adb shell dmesg > dmesg.txt
   ```

3. **Analyze system performance**
   ```bash
   adb shell dumpsys meminfo
   adb shell dumpsys cpuinfo
   ```

### Remote Debugging

If you have access to another device with working ROM:

1. **Use ADB over network**
   ```bash
   # On device
   adb tcpip 5555
   
   # On computer
   adb connect <device-ip>:5555
   ```

2. **SSH Access**
   Install an SSH server app on the device for remote terminal access.

## Advanced Techniques

### Patching Source Code

1. **Create patch files**
   ```bash
   cd path/to/project
   git diff > ../my_patch.patch
   ```

2. **Apply patches**
   ```bash
   cd path/to/project
   patch -p1 < ../my_patch.patch
   ```

### Building Specific Components

1. **Build only the kernel**
   ```bash
   cd kernel/samsung/sm8450
   make -j$(nproc --all)
   ```

2. **Build recovery image only**
   ```bash
   make recoveryimage -j$(nproc --all)
   ```

3. **Update vendor files only**
   ```bash
   make vendorimage -j$(nproc --all)
   ```

### Version Control

1. **Keep track of your changes**
   ```bash
   cd device/samsung/gts8
   git init
   git add .
   git commit -m "Initial device setup"
   ```

2. **Create branches for experiments**
   ```bash
   git checkout -b experimental_feature
   # Make changes
   git commit -am "Experimental feature"
   # If it works, merge back
   git checkout main
   git merge experimental_feature
   ```

## Community Resources

- **BananaDroid Telegram Group**: https://t.me/bananadroid
- **XDA Forums**: https://forum.xda-developers.com/
- **LineageOS Wiki**: https://wiki.lineageos.org/