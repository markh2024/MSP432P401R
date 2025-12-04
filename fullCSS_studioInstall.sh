#!/bin/bash

# Complete Code Composer Studio Installation Script for Debian 12
# This script handles everything: download, dependencies, installation, and XDS110 setup
# Supports CCS versions 12.8.1 and 20.0.0

set -e

# Auto-elevate to root if not already running as root
if [ "$EUID" -ne 0 ]; then 
    echo "This script requires root privileges. Re-running with sudo..."
    exec sudo "$0" "$@"
    exit $?
fi

echo "=========================================================================="
echo "    Complete TI Code Composer Studio Installation for Debian 12"
echo "=========================================================================="
echo ""

# ============================================================================
# Version Selection
# ============================================================================
echo "Please select Code Composer Studio version to install:"
echo ""
echo "  1) CCS 12.8.1 (Stable - Recommended for MSP432)"
echo "  2) CCS 20.0.0 (Latest)"
echo ""
read -p "Enter your choice (1 or 2): " VERSION_CHOICE
echo ""

case $VERSION_CHOICE in
    1)
        CCS_VERSION="12.8.1"
        CCS_DOWNLOAD_URL="https://dr-download.ti.com/software-development/ide-configuration-compiler-or-debugger/MD-J1VdearkvK/12.8.1/CCS12.8.1.00005_linux-x64.tar.gz"
        CCS_FILENAME="CCS12.8.1.00005_linux-x64.tar.gz"
        INSTALL_DIR="/ccs1281"
        INSTALLER_PATTERN="ccs_setup*.run"
        ;;
    2)
        CCS_VERSION="20.0.0"
        CCS_DOWNLOAD_URL="https://dr-download.ti.com/software-development/ide-configuration-compiler-or-debugger/MD-J1VdearkvK/20.0.0/CCS_20.0.0.00012_linux.zip"
        CCS_FILENAME="CCS_20.0.0.00012_linux.zip"
        INSTALL_DIR="/ccs2000"
        INSTALLER_PATTERN="ccs_setup*.run"
        ;;
    *)
        echo "ERROR: Invalid choice. Please run the script again and select 1 or 2."
        exit 1
        ;;
esac

echo "Selected: Code Composer Studio $CCS_VERSION"
echo "Installation directory: $INSTALL_DIR"
echo ""

TEMP_DIR="/tmp/ccs_complete_install"

# Get the actual user (not root)
ACTUAL_USER=$(logname 2>/dev/null || echo $SUDO_USER)
if [ -z "$ACTUAL_USER" ]; then
    ACTUAL_USER="mark"
fi

echo "Installing for user: $ACTUAL_USER"
echo ""
echo "This script will:"
echo "  1. Fix broken packages"
echo "  2. Fix APT duplicate sources"
echo "  3. Download CCS $CCS_VERSION"
echo "  4. Install all dependencies (libssl1.1, python3.9, libpython2.7, etc.)"
echo "  5. Install Code Composer Studio"
echo "  6. Setup XDS110 debugger"
echo ""
read -p "Press Enter to continue or Ctrl+C to cancel..."
echo ""

# ============================================================================
# STEP 1: Fix Broken Packages
# ============================================================================
echo "=========================================================================="
echo "STEP 1: Fixing Broken Packages"
echo "=========================================================================="
echo ""

echo ">>> Updating package lists"
apt update --fix-missing || true

echo ""
echo ">>> Fixing missing dependencies"
apt --fix-broken install -y || true

echo ""
echo ">>> Configuring unpacked packages"
dpkg --configure -a

echo ""
echo ">>> Cleaning package cache"
apt clean
apt autoclean
apt autoremove -y

echo ""
echo ">>> Checking for held packages"
HELD=$(dpkg --get-selections | grep hold || true)
if [ -n "$HELD" ]; then
    echo "Found held packages, removing hold state..."
    echo "$HELD" | awk '{print $1}' | xargs -I '{}' apt-mark unhold '{}'
fi

echo ""
echo ">>> Final dpkg configure"
dpkg --configure -a

echo ""
echo ">>> Final fix attempt"
apt install -f -y || true

echo "✓ Package repair complete!"
echo ""

# ============================================================================
# STEP 2: Fix APT Duplicate Sources
# ============================================================================
echo "=========================================================================="
echo "STEP 2: Fixing APT Duplicate Sources"
echo "=========================================================================="
echo ""

BACKUP_DIR="/root/apt_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "Creating backups in $BACKUP_DIR..."
cp /etc/apt/sources.list "$BACKUP_DIR/"
if [ -f /etc/apt/sources.list.d/backports.list ]; then
    cp /etc/apt/sources.list.d/backports.list "$BACKUP_DIR/"
fi

if [ -f /etc/apt/sources.list.d/backports.list ]; then
    echo "Removing duplicate backports.list file..."
    rm /etc/apt/sources.list.d/backports.list
    echo "✓ Removed backports.list"
fi

apt-get update 2>&1 | grep -i "configured multiple times" && {
    echo "WARNING: Duplicate warnings still present, but continuing..."
} || {
    echo "✓ No duplicate configuration warnings!"
}

echo ""

# ============================================================================
# STEP 3: Download CCS
# ============================================================================
echo "=========================================================================="
echo "STEP 3: Downloading Code Composer Studio $CCS_VERSION"
echo "=========================================================================="
echo ""

mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR"

if [ -f "$CCS_FILENAME" ]; then
    echo "CCS archive already exists, skipping download..."
else
    echo "Downloading CCS $CCS_VERSION (this may take several minutes)..."
    echo "URL: $CCS_DOWNLOAD_URL"
    wget --progress=bar:force "$CCS_DOWNLOAD_URL" -O "$CCS_FILENAME"
    echo "✓ Download complete!"
fi

echo ""

# ============================================================================
# STEP 4: Install CCS Dependencies
# ============================================================================
echo "=========================================================================="
echo "STEP 4: Installing CCS Dependencies"
echo "=========================================================================="
echo ""

echo ">>> Installing base dependencies..."
apt update
apt install -y \
    libgtk2.0-0 \
    libusb-1.0-0 \
    libncurses5 \
    libc6:i386 \
    libstdc++6:i386 \
    libxrender1 \
    libxext6 \
    libxi6 \
    unzip \
    wget

# Install libssl1.1
echo ""
echo ">>> Installing libssl1.1 from Debian snapshot..."
if ! dpkg -l | grep -q libssl1.1; then
    wget -q https://snapshot.debian.org/archive/debian-security/20240326T143010Z/pool/updates/main/o/openssl/libssl1.1_1.1.1n-0+deb11u5_amd64.deb
    dpkg -i libssl1.1_1.1.1n-0+deb11u5_amd64.deb
    rm -f libssl1.1_1.1.1n-0+deb11u5_amd64.deb
    echo "✓ libssl1.1 installed"
else
    echo "✓ libssl1.1 already installed"
fi

# Install Python 3.9
echo ""
echo ">>> Installing python3.9 runtime libraries..."

wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/libf/libffi/libffi7_3.3-6_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/m/mpdecimal/libmpdec3_2.5.1-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/libpython3.9-minimal_3.9.2-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/libpython3.9-stdlib_3.9.2-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/libpython3.9_3.9.2-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/python3.9-minimal_3.9.2-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/python3.9_3.9.2-1_amd64.deb

dpkg -i libffi7_3.3-6_amd64.deb
dpkg -i libmpdec3_2.5.1-1_amd64.deb
dpkg -i libpython3.9-minimal_3.9.2-1_amd64.deb
dpkg -i libpython3.9-stdlib_3.9.2-1_amd64.deb
dpkg -i libpython3.9_3.9.2-1_amd64.deb
dpkg -i python3.9-minimal_3.9.2-1_amd64.deb
dpkg -i python3.9_3.9.2-1_amd64.deb

rm -f libffi7_3.3-6_amd64.deb \
      libmpdec3_2.5.1-1_amd64.deb \
      libpython3.9-minimal_3.9.2-1_amd64.deb \
      libpython3.9-stdlib_3.9.2-1_amd64.deb \
      libpython3.9_3.9.2-1_amd64.deb \
      python3.9-minimal_3.9.2-1_amd64.deb \
      python3.9_3.9.2-1_amd64.deb

apt-get install -f -y

echo "✓ Python 3.9 installed"

# Install libpython2.7 and libgconf-2-4
echo ""
echo ">>> Installing libpython2.7..."
if ! dpkg -l | grep -q libpython2.7; then
    echo "deb http://deb.debian.org/debian bullseye main" > /etc/apt/sources.list.d/bullseye-temp.list
    apt-get update
    apt-get install -y libpython2.7
    rm /etc/apt/sources.list.d/bullseye-temp.list
    apt-get update
    echo "✓ libpython2.7 installed"
else
    echo "✓ libpython2.7 already installed"
fi

echo ""
echo ">>> Installing libgconf-2-4..."
if ! dpkg -l | grep -q libgconf-2-4; then
    apt-get install -y libgconf-2-4
    echo "✓ libgconf-2-4 installed"
else
    echo "✓ libgconf-2-4 already installed"
fi

echo ""
echo "✓ All dependencies installed!"
echo ""

# ============================================================================
# STEP 5: Extract and Install CCS
# ============================================================================
echo "=========================================================================="
echo "STEP 5: Installing Code Composer Studio $CCS_VERSION"
echo "=========================================================================="
echo ""

echo "Extracting CCS archive..."

# Extract based on file type
if [[ "$CCS_FILENAME" == *.tar.gz ]]; then
    tar -xzf "$CCS_FILENAME" -C "$TEMP_DIR"
elif [[ "$CCS_FILENAME" == *.zip ]]; then
    unzip -q "$CCS_FILENAME" -d "$TEMP_DIR"
else
    echo "ERROR: Unknown archive format"
    exit 1
fi

# Find the installer script
INSTALLER=$(find "$TEMP_DIR" -name "$INSTALLER_PATTERN" -type f | head -n 1)

if [ -z "$INSTALLER" ]; then
    echo "ERROR: CCS installer not found in extracted files"
    echo "Contents of temp directory:"
    ls -R "$TEMP_DIR"
    exit 1
fi

echo "Found installer: $INSTALLER"
chmod +x "$INSTALLER"

echo ""
echo "Running CCS installer (this will take several minutes)..."
echo "Installing to: $INSTALL_DIR"

# Run installer in unattended mode
"$INSTALLER" --mode unattended --prefix "$INSTALL_DIR"

echo ""
echo "✓ CCS installed to $INSTALL_DIR"

# Set proper ownership
echo "Setting ownership to $ACTUAL_USER..."
chown -R "$ACTUAL_USER":"$ACTUAL_USER" "$INSTALL_DIR"

echo ""

# ============================================================================
# STEP 6: Setup XDS110 Debugger
# ============================================================================
echo "=========================================================================="
echo "STEP 6: Setting up XDS110 Debugger"
echo "=========================================================================="
echo ""

XDS_DIR="$INSTALL_DIR/ccs/ccs_base/common/uscif/xds110"

if [ ! -d "$XDS_DIR" ]; then
    echo "WARNING: XDS110 directory not found at $XDS_DIR"
    echo "Skipping XDS110 setup. You may need to run it manually later."
else
    cd "$XDS_DIR"
    
    echo "Checking for connected XDS110 devices..."
    ./xdsdfu -e || true
    
    echo ""
    read -p "Is your MSP432 board connected via USB? (y/n): " -n 1 -r
    echo ""
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Updating XDS110 firmware..."
        ./xdsdfu -m || echo "Firmware update failed or not needed"
        
        echo ""
        echo "Please UNPLUG and REPLUG your MSP432 board now."
        read -p "Press Enter after reconnecting..."
        echo ""
    fi
    
    # Setup udev rules
    echo "Setting up USB permissions..."
    UDEV_FILE="/etc/udev/rules.d/71-ti-permissions.rules"
    
    cat > "$UDEV_FILE" << 'EOF'
# TI XDS110 Debug Probe
ATTRS{idVendor}=="0451", ATTRS{idProduct}=="bef3", MODE="0666", GROUP="plugdev"
ATTRS{idVendor}=="2047", ATTRS{idProduct}=="0013", MODE="0666", GROUP="plugdev"
SUBSYSTEM=="usb", ATTRS{idVendor}=="0451", ATTRS{idProduct}=="bef3", MODE="0666"
EOF
    
    echo "✓ udev rules created"
    
    # Reload udev
    udevadm control --reload-rules
    udevadm trigger
    echo "✓ udev rules reloaded"
    
    # Add user to plugdev group
    if groups "$ACTUAL_USER" | grep -q '\bplugdev\b'; then
        echo "✓ User $ACTUAL_USER already in plugdev group"
    else
        usermod -a -G plugdev "$ACTUAL_USER"
        echo "✓ User $ACTUAL_USER added to plugdev group"
        echo ""
        echo "⚠️  IMPORTANT: User must LOG OUT and LOG BACK IN for group changes!"
    fi
    
    # Verify device
    echo ""
    echo "Verifying XDS110 device..."
    ./xdsdfu -e || true
    
    echo ""
    echo "USB device check:"
    lsusb | grep -i "0451\|texas" || echo "No TI device found (board may not be connected)"
fi

# ============================================================================
# STEP 7: Create Desktop Launcher
# ============================================================================
echo ""
echo "=========================================================================="
echo "STEP 7: Creating Desktop Launcher"
echo "=========================================================================="
echo ""

cat > /usr/share/applications/ccs-$CCS_VERSION.desktop << EOF
[Desktop Entry]
Name=Code Composer Studio $CCS_VERSION
Comment=TI Code Composer Studio IDE
Exec=$INSTALL_DIR/ccs/eclipse/ccstudio
Icon=$INSTALL_DIR/ccs/eclipse/icon.xpm
Terminal=false
Type=Application
Categories=Development;IDE;
EOF

chmod 644 /usr/share/applications/ccs-$CCS_VERSION.desktop
echo "✓ Desktop launcher created"

# ============================================================================
# Cleanup
# ============================================================================
echo ""
echo "=========================================================================="
echo "Cleaning up temporary files..."
echo "=========================================================================="
cd /
rm -rf "$TEMP_DIR"
echo "✓ Cleanup complete"

# ============================================================================
# Final Summary
# ============================================================================
echo ""
echo "=========================================================================="
echo "                    ✓ INSTALLATION COMPLETE!"
echo "=========================================================================="
echo ""
echo "Code Composer Studio $CCS_VERSION has been successfully installed!"
echo ""
echo "Installation Details:"
echo "  • CCS Version: $CCS_VERSION"
echo "  • CCS Location: $INSTALL_DIR"
echo "  • Executable: $INSTALL_DIR/ccs/eclipse/ccstudio"
echo "  • Owner: $ACTUAL_USER"
echo ""
echo "Next Steps:"
echo "  1. LOG OUT and LOG BACK IN (required for USB permissions)"
echo "  2. Connect your MSP432 board via USB"
echo "  3. Launch CCS from applications menu or run:"
echo "     $INSTALL_DIR/ccs/eclipse/ccstudio"
echo "  4. Create a new project and start coding!"
echo ""
echo "Testing XDS110:"
echo "  Run: cd $INSTALL_DIR/ccs/ccs_base/common/uscif/xds110 && ./xdsdfu -e"
echo ""
echo "If you encounter issues:"
echo "  • Make sure you logged out and back in"
echo "  • Verify board is connected: lsusb | grep -i texas"
echo "  • Try running as: sudo $INSTALL_DIR/ccs/eclipse/ccstudio"
echo ""
echo "Happy coding with your MSP432!"
echo "=========================================================================="
echo ""
