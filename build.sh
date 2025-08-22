#!/bin/bash

# BananaDroid Build Script for Samsung Galaxy Tab S8 (SM8450)
# This script initiates the build process for BananaDroid ROM

echo "Starting BananaDroid build for Samsung Galaxy Tab S8..."
echo "This process may take several hours depending on your system specifications."
echo ""

# Navigate to the android directory
cd ~/android/bananadroid

# Set up environment
echo "Setting up build environment..."
source build/envsetup.sh

# Enable ccache
export USE_CCACHE=1
export CCACHE_EXEC=/usr/bin/ccache

# Lunch the device configuration
echo "Selecting device configuration..."
lunch banana_gts8-userdebug

# Clean build directory (optional)
echo "Do you want to perform a clean build? (y/n)"
read CLEAN_BUILD
if [ "$CLEAN_BUILD" = "y" ] || [ "$CLEAN_BUILD" = "Y" ]; then
  echo "Cleaning build directory..."
  make clean
  make clobber
fi

# Start the build process
echo "Starting build process..."
make banana -j$(nproc --all)

# Check if build was successful
if [ $? -eq 0 ]; then
  echo ""
  echo "Build completed successfully!"
  echo "The ROM files can be found in: out/target/product/gts8/"
  echo ""
  echo "Main files for flashing:"
  echo "- BananaDroid-<version>-Official-gts8-<date>.zip - The ROM package"
  echo "- boot.img - Boot image"
  echo "- recovery.img - Recovery image"
else
  echo ""
  echo "Build failed! Check the error messages above."
fi