#!/usr/bin/env bash
set -euo pipefail

BUNDLE_FILE="${1:-com.learnharness.LearnHarness-x86_64.flatpak}"

echo "=== Setting up Flathub remote ==="
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo

echo "=== Installing Flatpak Bundle ($BUNDLE_FILE) ==="
flatpak install -y --user --noninteractive "$BUNDLE_FILE"

echo "=== Verifying Installation Metadata ==="
flatpak info com.learnharness.LearnHarness

echo "=== Verifying Application Permissions ==="
flatpak info --show-permissions com.learnharness.LearnHarness

echo "=== Verifying Application Launch in Sandbox ==="
flatpak run --command=true com.learnharness.LearnHarness

echo "=== Verifying Clean Uninstallation ==="
flatpak uninstall -y --user --noninteractive com.learnharness.LearnHarness

echo "✓ Standalone bundle installation, sandbox execution, and removal verified!"
