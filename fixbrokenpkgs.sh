#!/bin/bash

echo "=============================================="
echo "    Debian 12 – Fix Broken Packages Script    "
echo "=============================================="
echo

set -e

echo ">>> STEP 1: Update package lists"
sudo apt update --fix-missing

echo
echo ">>> STEP 2: Fix missing dependencies"
sudo apt --fix-broken install -y || true

echo
echo ">>> STEP 3: Configure any packages that are unpacked but not configured"
sudo dpkg --configure -a

echo
echo ">>> STEP 4: Remove any partially-installed or corrupted packages"
sudo apt clean
sudo apt autoclean
sudo apt autoremove -y

echo
echo ">>> STEP 5: Try fixing again after cleanup"
sudo apt --fix-broken install -y || true

echo
echo ">>> STEP 6: Check for held packages"
HELD=$(dpkg --get-selections | grep hold || true)
if [ -n "$HELD" ]; then
    echo "Found held packages:"
    echo "$HELD"
    echo "Removing held state..."
    echo "$HELD" | awk '{print $1}' | sudo xargs -I '{}' apt-mark unhold '{}'
fi

echo
echo ">>> STEP 7: Re-run dpkg configure"
sudo dpkg --configure -a

echo
echo ">>> STEP 8: Full system fix attempt"
sudo apt install -f -y || true

echo
echo "=============================================="
echo "   Broken package repair complete."
echo "   If errors remain, show me the output."
echo "=============================================="
