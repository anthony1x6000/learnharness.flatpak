#!/usr/bin/env bash
set -euo pipefail

echo "=== Setting up Flathub runtime remote ==="
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo

if [[ -f repo.tar.gz && ! -d repo ]]; then
  echo "=== Extracting OSTree Repository Archive ==="
  tar -xzf repo.tar.gz
fi

if [[ ! -d repo ]]; then
  echo "::error::OSTree repository directory 'repo' not found!"
  exit 1
fi

REMOTE_NAME="learnharness-test"
GPG_REMOTE_ARGS=(--no-gpg-verify)
if [[ -f learnharness-public.gpg ]]; then
  GPG_REMOTE_ARGS=(--gpg-import=learnharness-public.gpg)
fi

echo "=== Adding OSTree Repository Remote ($REMOTE_NAME) ==="
flatpak remote-add --if-not-exists --user "${GPG_REMOTE_ARGS[@]}" "$REMOTE_NAME" "file://$(pwd)/repo"

echo "=== Querying Remote Repository for Available Applications ==="
flatpak remote-ls --user --show-details "$REMOTE_NAME"

echo "=== Inspecting Remote Application Metadata ==="
flatpak remote-info --user "$REMOTE_NAME" com.learnharness.LearnHarness

echo "=== Pulling and Installing Application from Repository ==="
flatpak install -y --user --noninteractive "$REMOTE_NAME" com.learnharness.LearnHarness

echo "=== Verifying Installation Details ==="
flatpak info com.learnharness.LearnHarness

echo "=== Verifying Application Permissions ==="
flatpak info --show-permissions com.learnharness.LearnHarness

echo "=== Verifying Application Launch in Sandbox ==="
flatpak run --command=true com.learnharness.LearnHarness

echo "=== Testing Incremental Pull & Update from Repository ==="
flatpak update -y --user --noninteractive com.learnharness.LearnHarness

echo "=== Verifying Clean Uninstallation & Remote Cleanup ==="
flatpak uninstall -y --user --noninteractive com.learnharness.LearnHarness
flatpak remote-delete --user "$REMOTE_NAME"

echo "✓ OSTree repository pull, installation, sandbox execution, and update flow verified successfully!"
