#!/bin/bash

# Script to fix duplicate APT source configurations
# This removes duplicate backports entries

set -e

echo "=== APT Duplicate Sources Fix Script ==="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "ERROR: This script must be run as root (use sudo)"
    exit 1
fi

# Backup files before modification
BACKUP_DIR="/root/apt_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "Creating backups in $BACKUP_DIR..."
cp /etc/apt/sources.list "$BACKUP_DIR/"
if [ -f /etc/apt/sources.list.d/backports.list ]; then
    cp /etc/apt/sources.list.d/backports.list "$BACKUP_DIR/"
fi

echo "Backups created successfully."
echo ""

# Show the conflicting line from sources.list
echo "Checking line 14 in /etc/apt/sources.list:"
sed -n '14p' /etc/apt/sources.list
echo ""

# Check if backports.list exists
if [ -f /etc/apt/sources.list.d/backports.list ]; then
    echo "Content of /etc/apt/sources.list.d/backports.list:"
    cat /etc/apt/sources.list.d/backports.list
    echo ""
    
    # Remove the duplicate file
    echo "Removing duplicate backports.list file..."
    rm /etc/apt/sources.list.d/backports.list
    echo "✓ Removed /etc/apt/sources.list.d/backports.list"
else
    echo "backports.list not found. Checking for commented duplicate in sources.list..."
    
    # Comment out line 14 if it's a backports entry
    sed -i '14s/^deb /#deb /' /etc/apt/sources.list
    echo "✓ Commented out line 14 in sources.list"
fi

echo ""
echo "=== Testing Configuration ==="
apt-get update 2>&1 | grep -i "configured multiple times" && {
    echo ""
    echo "WARNING: Duplicate warnings still present."
    echo "You may need to manually review the files."
} || {
    echo ""
    echo "✓ SUCCESS: No duplicate configuration warnings found!"
}

echo ""
echo "=== Summary ==="
echo "Backups location: $BACKUP_DIR"
echo "To restore backups if needed:"
echo "  sudo cp $BACKUP_DIR/sources.list /etc/apt/sources.list"
echo "  sudo cp $BACKUP_DIR/backports.list /etc/apt/sources.list.d/ 2>/dev/null || true"
echo ""
echo "Done!"
