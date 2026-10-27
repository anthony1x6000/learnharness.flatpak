#!/usr/bin/env bash
set -euo pipefail

# Extract Debian package contents
mkdir -p /app/main
ar x learnharness.deb
tar xf data.tar.*

if [ -d opt/LearnHarness ]; then
  cp -a opt/LearnHarness/* /app/main/
fi

# Install application icon directly from upstream package
for size in 16x16 24x24 32x32 48x48 64x64 128x128 256x256 512x512; do
  if [ -f "usr/share/icons/hicolor/${size}/apps/learnharness.png" ]; then
    install -Dm644 "usr/share/icons/hicolor/${size}/apps/learnharness.png" "/app/share/icons/hicolor/${size}/apps/com.learnharness.LearnHarness.png"
  fi
done

rm -rf data.tar.* control.tar.* debian-binary usr opt
patch-desktop-filename /app/main/resources/app.asar 2>/dev/null || true

# SUID sandbox does not work inside Flatpak; Zypak replaces it
rm -f /app/main/chrome-sandbox

# Install launcher binary
install -Dm755 learnharness.sh /app/bin/learnharness

# Install XDG Desktop entry and AppStream metadata
install -Dm644 com.learnharness.LearnHarness.desktop -t /app/share/applications/
install -Dm644 com.learnharness.LearnHarness.metainfo.xml -t /app/share/metainfo/
