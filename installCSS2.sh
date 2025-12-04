#!/bin/bash

# Script to install Code Composer Studio dependencies on Debian 12
# Installs libpython2.7 and libgconf-2-4

set -e

echo "=== Code Composer Studio Dependency Installer for Debian 12 ==="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "This script must be run as root (use sudo)"
    exit 1
fi

echo "Updating package lists..."
apt-get update

echo ""
echo "Installing libpython2.7..."
# Python 2.7 is not in Debian 12 repos by default, need to add bullseye repo temporarily
if ! dpkg -l | grep -q libpython2.7; then
    echo "deb http://deb.debian.org/debian bullseye main" > /etc/apt/sources.list.d/bullseye.list
    apt-get update
    apt-get install -y libpython2.7
    rm /etc/apt/sources.list.d/bullseye.list
    apt-get update
    echo "✓ libpython2.7 installed"
else
    echo "✓ libpython2.7 already installed"
fi

echo ""
echo "Installing libgconf-2-4..."
if ! dpkg -l | grep -q libgconf-2-4; then
    apt-get install -y libgconf-2-4
    echo "✓ libgconf-2-4 installed"
else
    echo "✓ libgconf-2-4 already installed"
fi

echo ""
echo "Verifying installations..."
if ldconfig -p | grep -q libpython2.7.so.1.0; then
    echo "✓ libpython2.7.so.1.0 found"
else
    echo "⚠ libpython2.7.so.1.0 not found in library cache"
fi

if ldconfig -p | grep -q libgconf-2.so.4; then
    echo "✓ libgconf-2.so.4 found"
else
    echo "⚠ libgconf-2.so.4 not found in library cache"
fi

echo ""
echo "=== Installation complete ==="
echo "You may need to restart Code Composer Studio for changes to take effect."
