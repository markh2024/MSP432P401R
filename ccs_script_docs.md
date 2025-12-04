# Complete Code Composer Studio Installation Script Documentation

## Overview

This comprehensive bash script automates the entire installation process of Texas Instruments Code Composer Studio (CCS) on Debian 12 Linux systems. It handles system preparation, dependency installation, CCS installation, and XDS110 debugger configuration.

---

## Table of Contents

1. [Script Architecture](#script-architecture)
2. [Auto-Elevation to Root](#auto-elevation-to-root)
3. [Version Selection System](#version-selection-system)
4. [Step-by-Step Breakdown](#step-by-step-breakdown)
5. [Key Technical Decisions](#key-technical-decisions)
6. [Error Handling](#error-handling)
7. [Troubleshooting](#troubleshooting)

---

## Script Architecture

### High-Level Flow

```
Start
  ↓
Auto-elevate to root privileges
  ↓
Present version selection menu (12.8.1 or 20.0.0)
  ↓
Fix broken packages (APT system repair)
  ↓
Fix APT duplicate sources
  ↓
Download selected CCS version
  ↓
Install all dependencies (Python, SSL, USB libraries)
  ↓
Extract and install CCS
  ↓
Configure XDS110 debugger firmware and permissions
  ↓
Create desktop launcher
  ↓
Cleanup and display summary
  ↓
End
```

---

## Auto-Elevation to Root

### Code Section:
```bash
if [ "$EUID" -ne 0 ]; then 
    echo "This script requires root privileges. Re-running with sudo..."
    exec sudo "$0" "$@"
    exit $?
fi
```

### How It Works:

1. **`$EUID`** - Environment variable containing the Effective User ID
   - Root user has EUID = 0
   - Regular users have EUID > 0

2. **`exec sudo "$0" "$@"`** - Critical line that performs auto-elevation:
   - `exec` - Replaces current process with new command
   - `sudo` - Elevates privileges
   - `"$0"` - References the script itself (script path)
   - `"$@"` - Passes all original arguments to the new instance

3. **Why This Matters:**
   - User can run `./script.sh` instead of `sudo ./script.sh`
   - Password prompt appears automatically
   - More user-friendly experience
   - Prevents "permission denied" errors

### Process Flow:
```
User runs: ./script.sh
  ↓
Script detects not root (EUID ≠ 0)
  ↓
Script re-executes itself with sudo
  ↓
User enters password
  ↓
Script continues with root privileges
```

---

## Version Selection System

### Code Section:
```bash
echo "Please select Code Composer Studio version to install:"
echo ""
echo "  1) CCS 12.8.1 (Stable - Recommended for MSP432)"
echo "  2) CCS 20.0.0 (Latest)"
echo ""
read -p "Enter your choice (1 or 2): " VERSION_CHOICE

case $VERSION_CHOICE in
    1)
        CCS_VERSION="12.8.1"
        CCS_DOWNLOAD_URL="https://dr-download.ti.com/..."
        CCS_FILENAME="CCS12.8.1.00005_linux-x64.tar.gz"
        INSTALL_DIR="/ccs1281"
        INSTALLER_PATTERN="ccs_setup*.run"
        ;;
    2)
        CCS_VERSION="20.0.0"
        CCS_DOWNLOAD_URL="https://dr-download.ti.com/..."
        CCS_FILENAME="CCS_20.0.0.00012_linux.zip"
        INSTALL_DIR="/ccs2000"
        INSTALLER_PATTERN="ccs_setup*.run"
        ;;
esac
```

### How It Works:

1. **Interactive Menu:**
   - `read -p` displays prompt and waits for user input
   - User enters 1 or 2
   - Input stored in `VERSION_CHOICE` variable

2. **Case Statement (Switch):**
   - Pattern matching on user input
   - Sets all version-specific variables in one block
   - Invalid input triggers error and exits

3. **Version-Specific Variables:**

   | Variable | CCS 12.8.1 | CCS 20.0.0 | Purpose |
   |----------|------------|------------|---------|
   | `CCS_VERSION` | "12.8.1" | "20.0.0" | Display name |
   | `CCS_DOWNLOAD_URL` | TI download link | TI download link | Where to get installer |
   | `CCS_FILENAME` | .tar.gz file | .zip file | Archive name |
   | `INSTALL_DIR` | /ccs1281 | /ccs2000 | Installation location |
   | `INSTALLER_PATTERN` | ccs_setup*.run | ccs_setup*.run | Installer file pattern |

4. **Why Separate Install Directories:**
   - Allows multiple CCS versions on same system
   - Prevents file conflicts
   - Easy version management
   - Clean uninstallation (just delete directory)

---

## Step-by-Step Breakdown

### STEP 1: Fix Broken Packages

#### Purpose:
Repair Debian package system before installing new software. Broken packages can cause installation failures.

#### What It Does:

```bash
apt update --fix-missing           # Updates package lists, ignores missing repos
apt --fix-broken install -y        # Fixes dependency issues
dpkg --configure -a                # Configures partially installed packages
apt clean                          # Clears package cache
apt autoclean                      # Removes obsolete package files
apt autoremove -y                  # Removes unused dependencies
```

#### Technical Details:

- **`dpkg`** - Low-level package manager (Debian Package)
- **`apt`** - High-level package manager (sits on top of dpkg)
- **`--fix-broken`** - Attempts to repair broken dependencies
- **`-a` flag** - "All" - configures all unpacked but unconfigured packages
- **`-y` flag** - Automatically answers "yes" to prompts

#### Held Packages:
```bash
HELD=$(dpkg --get-selections | grep hold || true)
```
- Some packages can be "held" (prevented from updating)
- Script detects held packages and releases them
- Prevents installation blocks

---

### STEP 2: Fix APT Duplicate Sources

#### Purpose:
Remove duplicate repository configurations that cause APT warnings.

#### Common Issue:
Debian systems sometimes have the same repository listed in multiple places:
- `/etc/apt/sources.list` (main config)
- `/etc/apt/sources.list.d/*.list` (additional configs)

#### What It Does:

```bash
BACKUP_DIR="/root/apt_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"
cp /etc/apt/sources.list "$BACKUP_DIR/"
```

1. Creates timestamped backup directory
2. Backs up current configuration
3. Removes duplicate `backports.list` file if it exists
4. Verifies fix by running `apt-get update`

#### Safety Features:
- **Always backs up** before making changes
- **Date-stamped backups** prevent overwrites
- **Restoration instructions** provided in output

---

### STEP 3: Download CCS

#### Purpose:
Download the selected CCS version from Texas Instruments servers.

#### Code:
```bash
mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR"

if [ -f "$CCS_FILENAME" ]; then
    echo "CCS archive already exists, skipping download..."
else
    wget --progress=bar:force "$CCS_DOWNLOAD_URL" -O "$CCS_FILENAME"
fi
```

#### How It Works:

1. **Create Temporary Directory:**
   - `/tmp/ccs_complete_install/`
   - Cleared at end of script
   - Prevents cluttering user directories

2. **Download Check:**
   - Tests if file already exists with `-f` flag
   - Skips download if found (saves time on reruns)
   - Useful for debugging or interrupted installations

3. **wget Options:**
   - `--progress=bar:force` - Shows download progress bar
   - `-O` - Output filename (saves with specific name)

4. **File Sizes:**
   - CCS 12.8.1: ~1.5 GB
   - CCS 20.0.0: ~2.0 GB
   - Download time: 5-15 minutes depending on connection

---

### STEP 4: Install CCS Dependencies

This is the most complex step, installing multiple library dependencies.

#### 4.1 Base Dependencies

```bash
apt install -y \
    libgtk2.0-0      # GTK+ 2.0 GUI toolkit
    libusb-1.0-0     # USB device access library
    libncurses5      # Terminal UI library
    libc6:i386       # 32-bit C standard library
    libstdc++6:i386  # 32-bit C++ standard library
    libxrender1      # X Rendering Extension
    libxext6         # X11 extensions
    libxi6           # X11 Input extension
    unzip            # ZIP archive extraction
    wget             # File downloader
```

**Why These Libraries:**
- CCS GUI uses GTK2 (not GTK3)
- XDS110 debugger needs libusb
- Some CCS tools are 32-bit (hence :i386 packages)
- X11 libraries needed for GUI rendering

#### 4.2 libssl1.1 Installation

**The Problem:**
- Debian 12 ships with libssl3
- CCS 12.8.1 requires libssl1.1
- libssl1.1 not in Debian 12 repositories

**The Solution:**
```bash
wget https://snapshot.debian.org/archive/debian-security/.../libssl1.1_1.1.1n-0+deb11u5_amd64.deb
dpkg -i libssl1.1_1.1.1n-0+deb11u5_amd64.deb
```

**Technical Details:**
- Downloads from Debian snapshot archive (historical package repository)
- Gets Debian 11 (Bullseye) version
- Uses `dpkg -i` for direct package installation
- Both libssl1.1 and libssl3 can coexist

#### 4.3 Python 3.9 Installation

**The Problem:**
- Debian 12 has Python 3.11
- CCS requires Python 3.9 libraries
- Specifically needs `libpython3.9.so.1.0`

**The Solution - Multi-Package Installation:**

```bash
wget [7 different .deb files from Debian snapshot]
dpkg -i libffi7_3.3-6_amd64.deb
dpkg -i libmpdec3_2.5.1-1_amd64.deb
dpkg -i libpython3.9-minimal_3.9.2-1_amd64.deb
dpkg -i libpython3.9-stdlib_3.9.2-1_amd64.deb
dpkg -i libpython3.9_3.9.2-1_amd64.deb
dpkg -i python3.9-minimal_3.9.2-1_amd64.deb
dpkg -i python3.9_3.9.2-1_amd64.deb
```

**Installation Order Matters:**
1. `libffi7` - Foreign Function Interface (base dependency)
2. `libmpdec3` - Multiple Precision Decimal (math library)
3. `libpython3.9-minimal` - Minimal Python runtime
4. `libpython3.9-stdlib` - Standard library
5. `libpython3.9` - Full Python library
6. `python3.9-minimal` - Minimal interpreter
7. `python3.9` - Full interpreter

**Dependency Chain:**
```
libffi7 ← libmpdec3 ← libpython3.9-minimal ← libpython3.9-stdlib
                                              ↓
                                         libpython3.9
                                              ↓
                                      python3.9-minimal
                                              ↓
                                          python3.9
```

#### 4.4 Python 2.7 Installation

**The Problem:**
- Python 2.7 reached end-of-life in 2020
- Not in Debian 12 repositories
- Some CCS tools still require libpython2.7

**The Solution - Temporary Repository Addition:**
```bash
echo "deb http://deb.debian.org/debian bullseye main" > /etc/apt/sources.list.d/bullseye-temp.list
apt-get update
apt-get install -y libpython2.7
rm /etc/apt/sources.list.d/bullseye-temp.list
apt-get update
```

**How It Works:**
1. Temporarily add Debian 11 (Bullseye) repository
2. Update package lists
3. Install libpython2.7 from Bullseye
4. **Immediately remove** temporary repository
5. Update again to clean package lists

**Why Remove Immediately:**
- Prevents mixing Debian 11 and 12 packages
- Avoids system instability
- Only needed for this one package

#### 4.5 libgconf-2-4 Installation

```bash
apt-get install -y libgconf-2-4
```

- GNOME configuration library
- Required by some CCS GUI components
- Still available in Debian 12

---

### STEP 5: Extract and Install CCS

#### Purpose:
Extract downloaded CCS archive and run the installer.

#### Archive Extraction:

```bash
if [[ "$CCS_FILENAME" == *.tar.gz ]]; then
    tar -xzf "$CCS_FILENAME" -C "$TEMP_DIR"
elif [[ "$CCS_FILENAME" == *.zip ]]; then
    unzip -q "$CCS_FILENAME" -d "$TEMP_DIR"
fi
```

**Pattern Matching:**
- `*.tar.gz` - Compressed tape archive (v12.8.1)
- `*.zip` - ZIP archive (v20.0.0)
- `-C` flag - Extract to specific directory
- `-q` flag - Quiet mode (suppress output)

#### Installer Discovery:

```bash
INSTALLER=$(find "$TEMP_DIR" -name "$INSTALLER_PATTERN" -type f | head -n 1)
```

**How It Works:**
- `find` - Searches directory tree
- `-name "ccs_setup*.run"` - Matches installer filename pattern
- `-type f` - Files only (not directories)
- `| head -n 1` - Takes first match (in case of multiple)
- Result stored in `$INSTALLER` variable

#### Running the Installer:

```bash
chmod +x "$INSTALLER"
"$INSTALLER" --mode unattended --prefix "$INSTALL_DIR"
```

**Installer Flags:**
- `--mode unattended` - Non-interactive installation (no GUI)
- `--prefix /ccs1281` - Installation directory

**Installation Process:**
- Extracts CCS files
- Sets up directory structure
- Configures environment
- Takes 5-10 minutes

#### Ownership Assignment:

```bash
ACTUAL_USER=$(logname 2>/dev/null || echo $SUDO_USER)
chown -R "$ACTUAL_USER":"$ACTUAL_USER" "$INSTALL_DIR"
```

**Why This Is Critical:**
- Script runs as root
- Files would be owned by root
- Normal user couldn't write to directory
- `chown -R` recursively changes ownership
- User can now modify CCS installation

**User Detection Logic:**
1. Try `logname` - Gets login username
2. If fails, use `$SUDO_USER` - Username that invoked sudo
3. If both fail, default to "mark"

---

### STEP 6: Setup XDS110 Debugger

#### Purpose:
Configure the XDS110 debug probe firmware and USB permissions.

#### 6.1 XDS110 Directory Discovery

```bash
XDS_DIR="$INSTALL_DIR/ccs/ccs_base/common/uscif/xds110"

if [ ! -d "$XDS_DIR" ]; then
    echo "WARNING: XDS110 directory not found"
    # Skip this step
fi
```

- Validates XDS110 tools exist
- Gracefully handles missing directory
- Continues installation if not found

#### 6.2 Device Detection

```bash
./xdsdfu -e
```

**xdsdfu Tool:**
- XDS Device Firmware Update utility
- `-e` flag - Enumerate connected devices
- Shows VID (Vendor ID) and PID (Product ID)

**Expected Output:**
```
VID: 0x0451    PID: 0xbef3
Device Name:   XDS110 Embed with CMSIS-DAP
Mode:          Runtime
```

#### 6.3 Firmware Update

```bash
if [[ $REPLY =~ ^[Yy]$ ]]; then
    ./xdsdfu -m
fi
```

**Interactive Check:**
- Asks if board is connected
- Only updates if user confirms
- `-m` flag - Automatic firmware update mode

**Update Process:**
1. Detects device in DFU mode
2. Downloads firmware to device
3. Writes firmware to flash
4. Reboots device
5. Device reconnects in Runtime mode

**Before Update:**
```
VID: 0x1cbe    PID: 0x00ff
Mode:          DFU
```

**After Update:**
```
VID: 0x0451    PID: 0xbef3
Mode:          Runtime
```

#### 6.4 USB Permissions (udev Rules)

**The Problem:**
- Linux restricts USB device access by default
- Only root can access USB devices
- Users get "permission denied" errors
- CCS can't communicate with debugger

**The Solution - udev Rules:**

```bash
cat > /etc/udev/rules.d/71-ti-permissions.rules << 'EOF'
ATTRS{idVendor}=="0451", ATTRS{idProduct}=="bef3", MODE="0666", GROUP="plugdev"
ATTRS{idVendor}=="2047", ATTRS{idProduct}=="0013", MODE="0666", GROUP="plugdev"
SUBSYSTEM=="usb", ATTRS{idVendor}=="0451", ATTRS{idProduct}=="bef3", MODE="0666"
EOF
```

**What Each Rule Means:**

| Component | Meaning |
|-----------|---------|
| `ATTRS{idVendor}=="0451"` | Match TI vendor ID |
| `ATTRS{idProduct}=="bef3"` | Match XDS110 product ID |
| `MODE="0666"` | Read/write permissions for all users |
| `GROUP="plugdev"` | Device owned by plugdev group |
| `SUBSYSTEM=="usb"` | Applies to USB subsystem |

**Permission Mode 0666:**
```
0666 = rw-rw-rw-
Owner: read + write
Group: read + write
Other: read + write
```

**Why "plugdev" Group:**
- Standard Linux group for hardware access
- Users in plugdev can access USB devices
- More secure than giving full root access

#### 6.5 Reload udev Rules

```bash
udevadm control --reload-rules
udevadm trigger
```

**udevadm - Device Manager:**
- `control --reload-rules` - Reloads all rule files
- `trigger` - Re-applies rules to connected devices
- Changes take effect immediately (no reboot needed)

#### 6.6 User Group Assignment

```bash
if groups "$ACTUAL_USER" | grep -q '\bplugdev\b'; then
    echo "Already in plugdev group"
else
    usermod -a -G plugdev "$ACTUAL_USER"
    echo "IMPORTANT: User must LOG OUT and LOG BACK IN"
fi
```

**Group Management:**
- `groups` - Lists user's groups
- `grep -q '\bplugdev\b'` - Checks if already member
  - `\b` - Word boundary (exact match)
  - `-q` - Quiet (just return true/false)
- `usermod -a -G` - Add user to group
  - `-a` - Append (don't remove from other groups)
  - `-G` - Supplementary group

**Why Logout Required:**
- Group membership loaded at login
- Current session doesn't see new group
- Must start new session to take effect

#### 6.7 Verification

```bash
./xdsdfu -e  # Check device again
lsusb | grep -i "0451\|texas"  # List USB devices
```

**lsusb Command:**
- Lists all USB devices on system
- Grep filters for TI devices
- Quick way to verify connection

---

### STEP 7: Create Desktop Launcher

#### Purpose:
Add CCS to application menu for easy access.

#### Code:
```bash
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
```

#### Desktop File Format:

| Field | Value | Purpose |
|-------|-------|---------|
| `Name` | CCS 12.8.1 | Display name in menu |
| `Comment` | Description | Tooltip text |
| `Exec` | Path to binary | Command to run |
| `Icon` | Path to icon | Menu icon |
| `Terminal` | false | Don't open terminal window |
| `Type` | Application | Entry type |
| `Categories` | Development;IDE; | Menu categories |

**File Location:**
- `/usr/share/applications/` - System-wide applications
- Visible to all users
- Integrated with desktop environment

**Permissions 644:**
```
644 = rw-r--r--
Owner: read + write
Group: read only
Other: read only
```

---

### STEP 8: Cleanup

#### Purpose:
Remove temporary files to free disk space.

```bash
cd /
rm -rf "$TEMP_DIR"
```

**What Gets Removed:**
- Downloaded CCS archive (~1.5-2 GB)
- Extracted installer files
- Temporary .deb packages
- All contents of `/tmp/ccs_complete_install/`

**Why Change Directory First:**
- Can't delete directory you're inside
- `cd /` ensures we're outside temp directory
- Safe deletion with `rm -rf`

---

## Key Technical Decisions

### 1. Why Bash Instead of Python/Other Languages?

**Advantages:**
- Native to all Linux systems
- Direct system command execution
- No additional dependencies
- System administration standard
- Easy to read and modify

### 2. Why Separate Installation Directories?

**Rationale:**
- `/ccs1281` for version 12.8.1
- `/ccs2000` for version 20.0.0

**Benefits:**
- Multiple versions can coexist
- Easy version switching
- Clean uninstallation (delete directory)
- No file conflicts
- Independent configurations

### 3. Why Download from TI Directly?

**Alternatives Considered:**
- Local file requirement
- Package repository

**Chosen Approach:**
- Direct download from TI servers
- Always gets latest patch version
- No manual download needed
- Verifiable source (official TI site)
- Automated process

### 4. Why So Many Python Versions?

**System Needs:**
- Debian 12: Python 3.11 (system default)
- CCS: Python 3.9 libraries (runtime requirement)
- Legacy tools: Python 2.7 (compatibility)

**All Three Coexist:**
```
/usr/bin/python3 → python3.11 (system)
/usr/bin/python3.9 → python3.9 (CCS)
/usr/lib/libpython2.7.so → python2.7 libraries (legacy)
```

### 5. Why Unattended Installation?

**Benefits:**
- No user interaction needed
- Scriptable and reproducible
- Can run overnight
- No GUI required
- Better for automation

**Drawback:**
- Can't customize installation options

**Mitigation:**
- Sensible defaults chosen
- Users can modify after installation

---

## Error Handling

### Strategy: "Continue on Error"

```bash
set -e  # Exit on error (at script start)
```

**But Many Commands Have:**
```bash
command || true  # Continue even if fails
command || echo "Warning but continuing"
```

### Why This Approach?

**Philosophy:**
- Better to complete 90% successfully
- Than fail completely at 50%
- User can fix specific issues afterward

### Examples:

**Package Fixing:**
```bash
apt --fix-broken install -y || true
```
- Tries to fix packages
- If fails, continues anyway
- Later steps might still succeed

**Device Detection:**
```bash
./xdsdfu -e || true
```
- Checks for device
- If not connected, continues
- User can configure later

**USB Device Listing:**
```bash
lsusb | grep -i "texas" || echo "No TI device found"
```
- Tries to find device
- If not found, shows message
- Doesn't stop installation

---

## Variable Management

### Critical Variables:

```bash
CCS_VERSION="12.8.1"              # Version string
CCS_DOWNLOAD_URL="https://..."    # Download location
CCS_FILENAME="CCS12.8.1..."       # Archive filename
INSTALL_DIR="/ccs1281"            # Installation directory
TEMP_DIR="/tmp/ccs_complete..."   # Temporary workspace
ACTUAL_USER="mark"                # Username for ownership
XDS_DIR="$INSTALL_DIR/ccs/..."   # XDS110 tools location
UDEV_FILE="/etc/udev/rules..."   # USB permissions file
```

### Variable Naming Convention:

- UPPERCASE - Script-level constants
- Mixed case - Local variables
- `${}` syntax - Clear variable boundaries

### User Detection Chain:

```bash
ACTUAL_USER=$(logname 2>/dev/null || echo $SUDO_USER)
if [ -z "$ACTUAL_USER" ]; then
    ACTUAL_USER="mark"
fi
```

**Fallback Logic:**
1. Try `logname` (most reliable)
2. If fails (`2>/dev/null` suppresses error), try `$SUDO_USER`
3. If both empty, hardcode "mark"
4. Test with `-z` (zero length string)

---

## Testing and Verification

### Built-in Verification Steps:

1. **Package System:**
   ```bash
   apt-get update 2>&1 | grep -i "configured multiple times"
   ```

2. **Python Libraries:**
   ```bash
   if [ -f /usr/lib/x86_64-linux-gnu/libpython3.9.so.1.0 ]; then
       echo "✓ libpython3.9.so.1.0 found"
   fi
   ```

3. **XDS110 Device:**
   ```bash
   ./xdsdfu -e
   lsusb | grep -i "0451\|texas"
   ```

4. **File Existence:**
   ```bash
   if [ ! -d "$XDS_DIR" ]; then
       echo "WARNING: XDS110 directory not found"
   fi
   ```

---

## Troubleshooting

### Common Issues and Solutions:

#### 1. "Permission Denied" when debugging

**Cause:** User not in plugdev group or didn't logout

**Solution:**
```bash
# Check group membership
groups

# If plugdev not listed:
sudo usermod -a -G plugdev $USER

# Then logout and login
```

#### 2. "libpython3.9.so.1.0 not found"

**Cause:** Python 3.9 installation failed

**Solution:**
```bash
# Check if file exists
ls -l /usr/lib/x86_64-linux-gnu/libpython3.9.so.1.0

# If missing, reinstall Python 3.9 section manually
```

#### 3. XDS110 not detected

**Cause:** Multiple possible issues

**Solution:**
```bash
# Check USB connection
lsusb | grep -i texas

# Check udev rules
cat /etc/udev/rules.d/71-ti-permissions.rules

# Reload udev
sudo udevadm control --reload-rules
sudo udevadm trigger

# Update firmware
cd /ccs1281/ccs/ccs_base/common/uscif/xds110
sudo ./xdsdfu -m
```

#### 4. CCS won't start

**Causes:**
- Missing dependencies
- Permission issues
- Corrupted installation

**Solutions:**
```bash
# Try running from terminal to see errors
/ccs1281/ccs/eclipse/ccstudio

# Check ownership
ls -l /ccs1281

# If owned by root, fix it:
sudo chown -R $USER:$USER /ccs1281

# Check for missing libraries
ldd /ccs1281/ccs/eclipse/ccstudio | grep "not found"
```

---

## Script Maintenance

### Updating for New CCS Versions:

To add CCS version 21.0.0:

```bash
# Add new case in version selection:
3)
    CCS_VERSION="21.0.0"
    CCS_DOWNLOAD_URL="https://dr-download.ti.com/.../CCS21.0.0..."
    CCS_FILENAME="CCS_21.0.0.00xxx_linux.zip"
    INSTALL_DIR="/ccs2100"
    INSTALLER_PATTERN="ccs_setup*.run"
    ;;
```

### Updating Python Version Requirements:

If CCS requires Python 3.10:

1. Change download URLs to Python 3.10 snapshot
2. Update all package names (3.9 → 3.10)
3. Update verification paths

---

## Performance Considerations

### Script Execution Time:

| Step | Time | Bottleneck |
|------|------|------------|
| Package fixing | 1-2 min | Disk I/O |
| APT sources | 10 sec | Network |
| CCS download | 5-15 min | **Internet speed** |
| Dependencies | 2-3 min | Network |
| CCS install | 5-10 min | **Disk I/O** |
| XDS110 setup | 1-2 min | USB firmware flash |
| Total | **15-35 min** | Network + Disk |

### Optimization Opportunities:

1. **Parallel Downloads:**
   - Could download dependencies while CCS downloads
   - Risk: More complex error handling

2. **Local Package Cache:**
   - Keep .deb files between runs
   - Faster reruns for testing

3. **Skip Confirmations:**
   - Make XDS110 setup fully automatic
   - Risk: Updates unwanted devices

---

## Security Considerations

### Privileged Operations:

Script requires root for:
- Package installation (`apt`, `dpkg`)
- System file modification (`/etc/udev/rules.d/`)
- User group management (`usermod`)
- USB device access

### Mitigation Strategies:

1. **Minimal Privilege Duration:**
   - Only requests sudo when needed
   - Drops to user privileges for file ownership

2. **Verification:**
   - Downloads from official TI URLs only
   - Could add checksum verification (not currently implemented)

3. **Backup Before Modify:**
   - Backs up APT sources before changes
   - Provides restoration commands

4. **Clear Feedback:**
   - Shows every command being executed
   - User can Ctrl+C at any time

---

## Future Enhancements

### Potential Improvements:

1. **Checksum Verification:**
   ```bash
   wget https://ti.com/CCS.tar.gz.sha256
   sha256sum -c CCS.tar.gz.