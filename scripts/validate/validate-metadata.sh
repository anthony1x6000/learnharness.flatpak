#!/usr/bin/env bash
set -euo pipefail

echo "=== Validating Desktop File ==="
desktop-file-validate com.learnharness.LearnHarness.desktop

echo "=== Validating AppStream Metainfo ==="
appstream-util validate-relax --nonet com.learnharness.LearnHarness.metainfo.xml
appstreamcli validate --no-net com.learnharness.LearnHarness.metainfo.xml

echo "✓ Desktop entry and AppStream metadata valid!"
