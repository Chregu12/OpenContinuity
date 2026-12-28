# OpenContinuity

A local-first companion for Android and macOS. The first milestone connects an authorized Android device to a Mac and opens an interactive mirror. File transfers and recoverable backups follow.

## Project principles

- Keep device data local by default. No account or cloud service required.
- Require explicit device selection and consent. Never enable debugging remotely.
- Report exactly which files were saved, skipped or failed. Never promise a full device image.
- Keep backups outside the source tree. Do not post device IDs, personal paths or private screenshots in issues.

## Roadmap

See the [issue tracker](https://github.com/Chregu12/OpenContinuity/issues) for acceptance criteria and dependencies. This project is in early development. Use independent backups until restore tests pass.

## Run the development preview

Requires macOS 13+, Swift 5.9+ (Xcode command line tools), Homebrew and a data-capable USB cable. From the checkout root run

```sh
brew install --cask android-platform-tools
brew install scrcpy
swift run OpenContinuity
```

Enable USB debugging in Android Developer options. Unlock the phone, connect it and approve only your trusted Mac. Click Refresh, check the model and serial, then click Mirror. Close the scrcpy window before quitting. Revoke debugging authorization on the phone when no longer needed.

This is a development build. It runs the helper directly from the checkout and depends on the terminal PATH. Rebuild after moving the checkout. No backup, pairing UI or bundled installer yet.

## Verification

Run `tests/mirror.sh` for offline fixture tests. To isolate the helper, use `bin/opencontinuity list` and `bin/opencontinuity mirror SERIAL` with your device's exact serial.

On a Mac, run `swift build` and launch the app. Check the empty state, reject the first USB prompt and confirm Mirror remains disabled. Approve and refresh. Verify that only the chosen phone responds to a click and typed text in a blank note. Disconnect during mirroring, reconnect, refresh and open a second session. Report OS versions and results without device identifiers.
