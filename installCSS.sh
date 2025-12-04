#!/bin/bash
set -e

echo "=== TI Code Composer Studio Installer for Debian 12 ==="
echo "This will install: libssl1.1, python3.9 libs, CCS dependencies, and configure CCS."

# ---------------------------
# 1. Install CCS dependencies
# ---------------------------
echo ">>> Installing base dependencies..."
sudo apt update
sudo apt install -y \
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

# ------------------------------------
# 2. Install libssl1.1 (Debian 11 copy)
# ------------------------------------
echo ">>> Installing libssl1.1 from Debian snapshot..."
if ! dpkg -l | grep -q libssl1.1; then
    wget -q https://snapshot.debian.org/archive/debian-security/20240326T143010Z/pool/updates/main/o/openssl/libssl1.1_1.1.1n-0+deb11u5_amd64.deb
    sudo dpkg -i libssl1.1_1.1.1n-0+deb11u5_amd64.deb
    rm -f libssl1.1_1.1.1n-0+deb11u5_amd64.deb
else
    echo "libssl1.1 already installed, skipping..."
fi

# ------------------------------------
# 3. Install Python 3.9 and dependencies
# ------------------------------------
echo ">>> Installing python3.9 runtime libraries with dependencies..."

# Download all required packages
echo "Downloading Python 3.9 packages..."
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/libf/libffi/libffi7_3.3-6_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/m/mpdecimal/libmpdec3_2.5.1-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/libpython3.9-minimal_3.9.2-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/libpython3.9-stdlib_3.9.2-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/libpython3.9_3.9.2-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/python3.9-minimal_3.9.2-1_amd64.deb
wget -q https://snapshot.debian.org/archive/debian/20220910T205248Z/pool/main/p/python3.9/python3.9_3.9.2-1_amd64.deb

# Install in correct dependency order
echo "Installing Python 3.9 packages..."
sudo dpkg -i libffi7_3.3-6_amd64.deb
sudo dpkg -i libmpdec3_2.5.1-1_amd64.deb
sudo dpkg -i libpython3.9-minimal_3.9.2-1_amd64.deb
sudo dpkg -i libpython3.9-stdlib_3.9.2-1_amd64.deb
sudo dpkg -i libpython3.9_3.9.2-1_amd64.deb
sudo dpkg -i python3.9-minimal_3.9.2-1_amd64.deb
sudo dpkg -i python3.9_3.9.2-1_amd64.deb

# Clean up downloaded files
rm -f libffi7_3.3-6_amd64.deb \
      libmpdec3_2.5.1-1_amd64.deb \
      libpython3.9-minimal_3.9.2-1_amd64.deb \
      libpython3.9-stdlib_3.9.2-1_amd64.deb \
      libpython3.9_3.9.2-1_amd64.deb \
      python3.9-minimal_3.9.2-1_amd64.deb \
      python3.9_3.9.2-1_amd64.deb

# Fix any remaining dependency issues
sudo apt-get install -f -y

# Verify libpython3.9.so.1.0 is available
echo ">>> Verifying Python 3.9 shared library..."
if [ -f /usr/lib/x86_64-linux-gnu/libpython3.9.so.1.0 ]; then
    echo "✓ libpython3.9.so.1.0 found"
else
    echo "⚠ Warning: libpython3.9.so.1.0 not found in expected location"
    echo "  Searching for the library..."
    find /usr/lib -name "libpython3.9.so*" 2>/dev/null || echo "  Not found!"
fi

# ---------------------------
# 4. Install Code Composer
# ---------------------------
echo ">>> Installing Code Composer Studio..."

# The user must place the CCS zip file here:
CCS_ZIP=$(ls ./ccs*.zip 2>/dev/null | head -n 1 || true)

if [ -z "$CCS_ZIP" ]; then
    echo "ERROR: Please download CCS (Linux version) from TI and place it in this folder."
    echo "Example: ccs_12.6.0.00008_linux-x64.zip"
    echo "Then re-run this script."
    exit 1
fi

echo "Found CCS installer: $CCS_ZIP"

# Extract CCS
mkdir -p /tmp/ccs_install
unzip -q "$CCS_ZIP" -d /tmp/ccs_install

# Installer typically is ccs_setup_*/ccs_setup_*
SETUP=$(find /tmp/ccs_install -name "ccs_setup*" -type f | head -n 1)

if [ -z "$SETUP" ]; then
    echo "ERROR: CCS setup script not found in extracted files."
    exit 1
fi

sudo chmod +x "$SETUP"
echo "Running CCS installer..."
sudo "$SETUP" --mode unattended --prefix /opt/ccs

# Clean up installation files
rm -rf /tmp/ccs_install

# -----------------------------------
# 5. Create desktop launcher
# -----------------------------------
echo ">>> Creating desktop launcher..."
cat <<EOF | sudo tee /usr/share/applications/ccs.desktop >/dev/null
[Desktop Entry]
Name=Code Composer Studio
Comment=TI CCS IDE
Exec=/opt/ccs/ccs/eclipse/ccstudio
Icon=/opt/ccs/ccs/eclipse/icon.xpm
Terminal=false
Type=Application
Categories=Development;IDE;
EOF

sudo chmod 644 /usr/share/applications/ccs.desktop

echo ""
echo "========================================"
echo ">>> CCS installation complete!"
echo "========================================"
echo ""
echo "You can start CCS from your applications menu or run:"
echo "  /opt/ccs/ccs/eclipse/ccstudio"
echo ""
echo "Python 3.9 installed at: $(which python3.9 2>/dev/null || echo 'Not in PATH')"
echo ""
