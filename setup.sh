#!/bin/bash

# BananaDroid Build Environment Setup for Samsung Galaxy Tab S8
# This script installs all necessary packages and dependencies for building BananaDroid

echo "Setting up build environment for BananaDroid ROM..."
echo "This will install necessary packages and dependencies."
echo "Please make sure you have at least 200GB of free disk space."
echo ""

# Update package lists
echo "Updating package lists..."
sudo apt update

# Install required packages
echo "Installing required packages..."
sudo apt install -y git-core gnupg flex bison build-essential zip curl zlib1g-dev gcc-multilib g++-multilib libc6-dev-i386 lib32ncurses5-dev x11proto-core-dev libx11-dev lib32z1-dev libgl1-mesa-dev libxml2-utils xsltproc unzip fontconfig

# Install OpenJDK
echo "Installing OpenJDK..."
sudo apt install -y openjdk-11-jdk

# Install repo tool
echo "Installing repo tool..."
mkdir -p ~/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo

# Add repo to path
if ! grep -q "PATH=~/bin:\$PATH" ~/.bashrc; then
  echo 'export PATH=~/bin:$PATH' >> ~/.bashrc
fi

# Setup git config if not already configured
if [ -z "$(git config --get user.name)" ]; then
  echo "Setting up git configuration..."
  echo "Please enter your name for git commits:"
  read GIT_USERNAME
  git config --global user.name "$GIT_USERNAME"
  
  echo "Please enter your email for git commits:"
  read GIT_EMAIL
  git config --global user.email "$GIT_EMAIL"
fi

# Setup ccache for faster builds
echo "Setting up ccache for faster builds..."
sudo apt install -y ccache
if ! grep -q "export USE_CCACHE=1" ~/.bashrc; then
  echo 'export USE_CCACHE=1' >> ~/.bashrc
  echo 'export CCACHE_EXEC=/usr/bin/ccache' >> ~/.bashrc
  echo 'export CCACHE_DIR=~/.ccache' >> ~/.bashrc
fi

# Create directory for sources
mkdir -p ~/android/bananadroid

echo ""
echo "Build environment setup complete!"
echo "Please run the following commands to continue:"
echo "source ~/.bashrc"
echo "cd ~/android/bananadroid"
echo "./init.sh"
echo ""
echo "Note: You may need to restart your terminal for changes to take effect."