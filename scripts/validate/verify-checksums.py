#!/usr/bin/env python3
import base64
import re
import sys
import urllib.request

MANIFEST = "com.learnharness.LearnHarness.yaml"

with open(MANIFEST, "r", encoding="utf-8") as f:
    manifest = f.read()

# Match the pinned sha512 within the deb release source
deb_match = re.search(
    r"LearnHarness-\d+\.\d+\.\d+-amd64\.deb\n\s+sha512:\s+([0-9a-fA-F]{128})", manifest
)

if not deb_match:
    print("::error::Could not extract deb sha512 checksum from manifest!", file=sys.stderr)
    sys.exit(1)

manifest_sha512 = deb_match.group(1).lower()

version_match = re.search(r"v(\d+\.\d+\.\d+)/LearnHarness-\d+\.\d+\.\d+-amd64\.deb", manifest)
if not version_match:
    print("::error::Could not extract version from manifest URL!", file=sys.stderr)
    sys.exit(1)
version = version_match.group(1)

print(f"=== Verifying Release v{version} Hash ===")
feed_url = (
    f"https://github.com/amosblomqvist/learnharness/releases/download/v{version}/latest-linux.yml"
)

feed = urllib.request.urlopen(feed_url, timeout=30).read().decode()

# electron-updater publishes the deb's sha512 as base64 in latest-linux.yml
feed_match = re.search(
    r"LearnHarness-\d+\.\d+\.\d+-amd64\.deb\n\s+sha512:\s+(\S+)", feed
)

if not feed_match:
    print("::error::Could not extract deb sha512 from latest-linux.yml!", file=sys.stderr)
    sys.exit(1)

upstream_sha512 = base64.b64decode(feed_match.group(1)).hex()

print(f"Manifest sha512 (hex):      {manifest_sha512}")
print(f"Upstream sha512 (hex):      {upstream_sha512}")

if manifest_sha512 != upstream_sha512:
    print(
        f"::error::sha512 mismatch: expected {upstream_sha512}, found {manifest_sha512}",
        file=sys.stderr,
    )
    sys.exit(1)

print("✓ Release checksum verified successfully!")
