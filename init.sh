#!/bin/bash

# BananaDroid Repository Initialization Script
# This script initializes the BananaDroid repository and downloads the source code

echo "Initializing BananaDroid repository..."
echo "This will download the BananaDroid source code."
echo "This may take several hours depending on your internet connection."
echo ""

# Navigate to the android directory
cd ~/android/bananadroid

# Initialize repo with BananaDroid manifest
echo "Initializing repo with BananaDroid manifest..."
repo init -u https://github.com/bananadroid/android_manifest.git -b 13 --depth=1

# Sync the repo (download source code)
echo "Syncing repo (downloading source code)..."
echo "This will take a while. Be patient."
repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags

# Configure ccache
echo "Configuring ccache..."
ccache -M 50G

echo ""
echo "Repository initialization complete!"
echo "Please run the following command to set up device-specific files:"
echo "./device_setup.sh"