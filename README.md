# LearnHarness Flatpak (`com.learnharness.LearnHarness`)

**Warning**: This is an unofficial Flatpak build of LearnHarness, generated from the official upstream-built `.deb` packages here: https://github.com/amosblomqvist/learnharness/releases

Flatpak packaging for the LearnHarness learning agent (`com.learnharness.LearnHarness`). Structured after [anthony1x6000/io.filen.desktop](https://github.com/anthony1x6000/io.filen.desktop).

## Installation

### Install from repo

With the repo, you get automatic updates. [CI](https://github.com/anthony1x6000/learnharness.flatpak/blob/main/scripts/actions/auto-update.sh) is made to automatically package a new LearnHarness release upstream.

Ensure Flathub and the LearnHarness repository are added:

```bash
# Add Flathub for runtime dependencies
flatpak remote-add --if-not-exists --user flathub https://dl.flathub.org/repo/flathub.flatpakrepo

# Add LearnHarness repository
flatpak remote-add --if-not-exists --user learnharness https://anthony1x6000.github.io/learnharness.flatpak/learnharness.flatpakrepo
```

Install:

```bash
flatpak install --user learnharness com.learnharness.LearnHarness
```

With the repo added, you can check for updates with:

```bash
flatpak update
```

### Install the .flatpak, no repo

```bash
flatpak install --user https://github.com/anthony1x6000/learnharness.flatpak/releases/latest/download/com.learnharness.LearnHarness.flatpak
```

## Run the app

```bash
flatpak run com.learnharness.LearnHarness
```

## Default permissions

- Network access (required: the app talks to 30+ LLM providers with your own keys)
- `~/Downloads` (via the xdg-download portal)
- `~/.var/app/com.learnharness.LearnHarness/` (app data; your knowledge graph, notes, and API keys live here)

If you want more directories, use [Flatseal](https://flathub.org/en/apps/com.github.tchx84.Flatseal) and add new directories.

You can also use CLI:

```bash
flatpak override --user --filesystem=~/Documents com.learnharness.LearnHarness
```

## Building & maintaining

- `scripts/build/build-flatpak.sh` — builds the app from `com.learnharness.LearnHarness.yaml` into an OSTree repo, generates static deltas, and exports a signed single-file bundle.
- `scripts/build/publish-release.sh` — attaches a bundle to a GitHub release.
- `scripts/test/` — install-and-launch tests for the bundle and the OSTree repo.
- `scripts/validate/` — desktop/metainfo validation plus a checksum cross-check against the upstream `latest-linux.yml` electron-updater feed.
- `scripts/actions/auto-update.sh` — daily CI job: flatpak-external-data-checker re-pins the manifest, metainfo gets a new release entry, build, tag, release, push.
- `.github/workflows/build.yml` deploys the OSTree repo to GitHub Pages on every push to `main`.

## GPG signing keys

CI signs the OSTree repo and bundle with a GPG key you provide. The build script imports the private key from the `GPG_PRIVATE_KEY` secret and embeds the public key from the committed `learnharness-public.gpg` file, so **no passphrase-protected key should be used** (the import uses `--pinentry-mode loopback` with no passphrase prompt and would hang CI otherwise). Generate once, locally:

### 1. Generate the key pair (no passphrase)

```bash
gpg --batch --pinentry-mode loopback --passphrase '' \
  --quick-generate-key "LearnHarness Flatpak CI <33004321+anthony1x6000@users.noreply.github.com>" rsa4096 sign never
```

(Or interactively: `gpg --full-generate-key` → RSA and RSA, 4096 bits, never expires, empty passphrase.)
gpg also drops an auto-generated revocation certificate into `~/.gnupg/openpgp-revocs.d/` — keep it safe.

### 2. Export the public key and commit it to the repo root

```bash
FPR=$(gpg --list-secret-keys --with-colons '33004321+anthony1x6000@users.noreply.github.com' | awk -F: '/^fpr:/ {print $10; exit}')
echo "Fingerprint: $FPR"
gpg --armor --export "$FPR" > learnharness-public.gpg
git add learnharness-public.gpg
```

The build script, repo-install test, and Pages deployment auto-detect this file; until it exists, builds are unsigned and the repo advertises `gpg-verify=false`.

### 3. Export the private key and store it as a GitHub Actions secret

```bash
gpg --armor --export-secret-keys "$FPR" > GPG_PRIVATE_KEY.txt
gh secret set GPG_PRIVATE_KEY < GPG_PRIVATE_KEY.txt
rm GPG_PRIVATE_KEY.txt
```

(Or on GitHub: **Settings → Secrets and variables → Actions → New repository secret**, name `GPG_PRIVATE_KEY`, paste the file contents.) An optional `GPG_PASSPHRASE` secret is referenced by the workflows but unused by the scripts. Keep the private key out of the repo and out of commits.

## License

The LearnHarness upstream app is licensed under [AGPL-3.0](https://github.com/amosblomqvist/learnharness); this repository ships the same license text (see [LICENSE](LICENSE)).

# AI use and credit

- This Flatpak packaging was created with an AI coding assistant (GLM via DeepSeek Harness), modeled on [anthony1x6000/io.filen.desktop](https://github.com/anthony1x6000/io.filen.desktop), which was itself created with Google Antigravity.
- All packaging scripts live inside [scripts/](https://github.com/anthony1x6000/learnharness.flatpak/tree/main/scripts), so you can audit the code for yourself.
- LearnHarness upstream: https://github.com/amosblomqvist/learnharness
