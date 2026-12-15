# Building and testing

## CI build

1. Open the repository's **Actions** tab.
2. Select **opencode**.
3. Choose **Run workflow**.
4. For the first run, use `channel=auto` and `draft=true`.
5. Inspect every job and download the artifacts from the resulting draft release.

The workflow currently targets an ARM64 GitHub-hosted runner. It may take several minutes and requires the upstream build dependencies to remain available.

## Device validation

On a real ARM64 Android device with Termux (Android 10+):

```sh
pkg update
pkg install file binutils
file ./opencode
readelf -h ./opencode
chmod +x ./opencode
./opencode --version
./opencode
```

Then verify interactive TUI input, terminal resize, shell/PTY commands, project opening, and one configured provider. Check the release checksum before installation:

```sh
sha256sum -c SHA256SUMS
```

A successful CI build is not sufficient to claim device compatibility. Publish a stable release only after the on-device smoke tests pass.

## Updating upstream

Update the OpenCode pin in `versions.json` and update the patch set as necessary. Run the patch-apply/preparation step against the new upstream ref before merging. Never auto-publish a stable build if patches fail.
