# Maintaining this tap

This repo only holds package definitions. Binaries are published to the GitHub Releases page of each project; this tap is updated by bumping the `version` and `sha256` fields.

## Continuous integration

`.github/workflows/tests.yml` runs `brew test-bot` on every push to `main` that touches
`Casks/`, `Formula/`, `bin/` or a workflow: `brew style`, `brew readall --os=all
--arch=all` and `brew audit` over the whole tap, on Linux and macOS. A push that only
changes documentation does not start a run.

The Intel macOS runner only wakes up for pull requests, and only installs and tests the
formulae's Intel binaries: it has no `shellcheck` bottle, so the syntax phase (already run on Linux
and arm64) would compile shellcheck from source there, thirteen minutes instead of forty-five
seconds.

CI lints the definitions; it never downloads a release asset. A bump with the right
`version` and a stale `sha256` passes green, so check the hash yourself before committing:

```bash
shasum -a 256 <downloaded-asset>
```

## Releasing and updating packages

### Apex (cask)

Each release publishes a DMG. Update `Casks/apex.rb`:

1. Upload `Apex_<version>_aarch64.dmg` to the GitHub Release.
2. `shasum -a 256 Apex_<version>_aarch64.dmg`
3. Bump `version` and `sha256` in `Casks/apex.rb`.
4. Commit and push this tap.

### Asterism (cask)

Each release publishes a DMG. Update `Casks/asterism.rb`:

1. Upload `Asterism_<version>_aarch64.dmg` to the GitHub Release.
2. `shasum -a 256 Asterism_<version>_aarch64.dmg`
3. Bump `version` and `sha256` in `Casks/asterism.rb`.
4. Commit and push this tap.

### Curie (cask)

Each release publishes a DMG. Update `Casks/curie.rb`:

1. Upload `Curie_<version>_aarch64.dmg` to the GitHub Release.
2. `shasum -a 256 Curie_<version>_aarch64.dmg`
3. Bump `version` and `sha256` in `Casks/curie.rb`.
4. Commit and push this tap.

### Fizza (formula)

Each release publishes platform tarballs. Update `Formula/fizza.rb`:

1. Publish `fizza_<version>_{darwin,linux}_{arm64,amd64}.tar.gz`.
2. Copy hashes from `fizza_<version>_checksums.txt` (or `shasum -a 256`).
3. Bump `version` and every platform `sha256` in `Formula/fizza.rb`.
4. Commit and push this tap.

### ftm (formula)

Each release publishes raw platform binaries (no tarball wrapper). Update `Formula/ftm-cli.rb`:

1. Publish `ftm-{linux-x64,linux-arm64,macos-x64,macos-arm64,windows-x64.exe}`.
2. `shasum -a 256` each one.
3. Bump `version` and every platform `sha256` in `Formula/ftm-cli.rb`.
4. Commit and push this tap.

The `bin.install "..." => "ftm"` rename keeps the installed binary name stable regardless of platform.

### rella (formula)

Each release publishes raw platform binaries (no tarball wrapper). Update `Formula/rella.rb`:

1. Publish `rella-{macos,linux}-{arm64,x64}`.
2. Copy hashes from `SHA256SUMS` or run `shasum -a 256` on each one.
3. Bump the version in every URL and every platform `sha256` in `Formula/rella.rb`.
4. Commit and push this tap.

The `bin.install "..." => "rella"` rename keeps the installed binary name stable regardless of platform. `rella update` intentionally defers to `brew upgrade` for tap installs.

### ftm (cask)

The macOS desktop pipeline zips the Wails `.app` as `ftm-desktop-macos.app.zip`. Update `Casks/ftm.rb`:

1. Publish `ftm-desktop-macos.app.zip` (the `package-macos-app.sh` script in the ftm repo does this automatically during release).
2. `shasum -a 256 ftm-desktop-macos.app.zip`
3. Bump `version` and `sha256` in `Casks/ftm.rb`.
4. Commit and push this tap.

### Pulso (cask)

Each release publishes an arm64 DMG. Update `Casks/pulso.rb`:

1. Publish `Pulso_<version>_aarch64.dmg`.
2. `shasum -a 256 Pulso_<version>_aarch64.dmg`
3. Bump `version` and `sha256` in `Casks/pulso.rb`.
4. Commit and push this tap.

Every cask signs the app and clears quarantine with `postflight_steps` and the
`{{appdir}}` token. The legacy `postflight` block is gone from all of them, so a new
cask should follow the same declarative form.

`brew upgrade` only installs a new build once `version` and `sha256` change.

## Gatekeeper on macOS

Except for `smithy` (whose Java runtime is signed upstream), none of the packages are notarized. The tap ad-hoc codesigns and strips quarantine xattrs on install. If macOS still blocks them:

```bash
# Apex
codesign --force --deep --sign - /Applications/Apex.app
xattr -cr /Applications/Apex.app

# Curie
codesign --force --deep --sign - /Applications/Curie.app
xattr -cr /Applications/Curie.app

# Asterism
codesign --force --deep --sign - /Applications/Asterism.app
xattr -cr /Applications/Asterism.app

# Fizza (Homebrew)
codesign --force --sign - "$(brew --prefix)/opt/fizza/bin/fizza"
xattr -cr "$(brew --prefix)/opt/fizza/bin/fizza"

# ftm desktop (Homebrew cask)
codesign --force --deep --sign - /Applications/Foundry\ Tunnel\ Manager.app
xattr -cr /Applications/Foundry\ Tunnel\ Manager.app

# Pulso (Homebrew cask)
codesign --force --deep --sign - /Applications/Pulso.app
xattr -cr /Applications/Pulso.app

# ftm CLI (Homebrew)
codesign --force --sign - "$(brew --prefix)/opt/ftm-cli/bin/ftm"
xattr -cr "$(brew --prefix)/opt/ftm-cli/bin/ftm"

# yir CLI (Homebrew)
codesign --force --sign - "$(brew --prefix)/opt/yir/bin/yir"
xattr -cr "$(brew --prefix)/opt/yir/bin/yir"

# or reinstall any of the casks without quarantine
HOMEBREW_CASK_OPTS="--no-quarantine" brew reinstall --cask sthbryan/tap/<name>
```

## Migrating an app's bundle id

When a cask's underlying app changes bundle id (e.g. `com.curie.app` → `com.justcallmebryan.curie`), the user's existing state under the old id is orphaned. `bin/migrate-bundle.sh` moves the four `~/Library/*` paths the cask `zap trash` lists to the new id, so a normal `brew upgrade --cask` does not silently wipe settings.

```bash
# Dry-run first to see what would move
bin/migrate-bundle.sh --from com.curie.app --to com.justcallmebryan.curie --dry-run

# Then run for real, then upgrade the cask
bin/migrate-bundle.sh --from com.curie.app --to com.justcallmebryan.curie
brew upgrade --cask sthbryan/tap/curie
```

The script is idempotent: missing sources are skipped, and existing destinations are not overwritten. After the migration, the old bundle id directory will be gone, so the `zap trash` paths in the cask should be updated to the new id at the same time the cask is bumped.

### Vistan (formula)

Each release publishes platform tarballs. Update `Formula/vistan.rb`:

1. Publish `vistan_<version>_{darwin,linux}_{arm64,amd64}.tar.gz`.
2. Copy hashes from `checksums.txt` on the release page (or `shasum -a 256`).
3. Replace the version in every `url` and every `sha256`; the formula carries no
   `version` line, the URL is what Homebrew scans.
4. Commit and push this tap.

### Smithy (formula)

Each release publishes four platform zips with a `.sha256` sidecar per asset.
Update `Formula/smithy.rb`:

1. Publish `smithy-cli-{darwin-x86_64,darwin-aarch64,linux-x86_64,linux-aarch64}.zip`.
2. Copy the hashes from the `<asset>.sha256` files on the release page (or
   `shasum -a 256`).
3. Replace the version in every `url` and every `sha256`; the formula carries no
   `version` line, the URL is what Homebrew scans.
4. Commit and push this tap.

The archive carries a signed, self-contained Java runtime. `preserve_rpath`
keeps Homebrew from rewriting its dylib ids, `libexec` keeps `java` and `keytool`
off your `PATH`, and `post_install_steps` runs `smithy warmup` to create
`lib/smithy.aot`. Do not ad-hoc codesign its binaries.

### yir (formula)

Each release publishes raw binaries plus `checksums.txt`. Update `Formula/yir.rb`:

1. Publish `yir-{darwin-amd64,darwin-arm64,linux-amd64,linux-arm64}`.
2. Copy the hashes from `checksums.txt` on the release page (or `shasum -a 256`).
3. Replace the version in every `url` and every `sha256`; the formula carries no
   `version` line, the URL is what Homebrew scans.
4. Commit and push this tap.

The `bin.install "..." => "yir"` rename keeps the installed name stable.

### smithy (formula `smithy-cli`, cask `smithy-desktop`)

Each smithy release publishes `smithy-{darwin,linux}-{arm64,amd64}.tar.gz` with `checksums.txt`,
and the desktop bundles with `desktop-checksums.txt`.

1. Copy the four archive hashes from `checksums.txt` into `Formula/smithy-cli.rb` and bump the
   version in every URL.
2. Copy the `smithy-desktop-darwin-aarch64.dmg` hash from `desktop-checksums.txt` (releases before
   v0.31: `shasum -a 256` the dmg) into `Casks/smithy-desktop.rb` and bump `version`.
3. Commit and push this tap.

`smithy-cli` and the AWS `smithy` formula both install `bin/smithy`, so each declares
`conflicts_with` the other.
