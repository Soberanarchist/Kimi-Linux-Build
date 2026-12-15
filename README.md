# Kimi Linux Community Build

This project builds an experimental Linux launcher from a user-provided Kimi Windows installer. It uses the JavaScript application bundled by Kimi with the matching Linux Electron runtime, then adds Linux launchers for Kimi Work's Daimon agent.

Kimi's installer and application remain the property of Moonshot AI. They are not included in this repository. Use this project only with software you are allowed to use, and review Kimi's terms and applicable law before redistributing a build.

## Requirements

Ubuntu/Debian-style Linux, x86_64, `bash`, `7z`, `node` 22 or newer, `curl`, `unzip`, and `tar`. A desktop session is required to run the application.

## Build

Place the official installer in this directory, then run:

```bash
./build.sh kimi_3.2.33.exe
```

The builder downloads and verifies Electron 43.7.7, extracts the app locally, adds the Linux Work launchers and tokenizer, and creates `dist/kimi-linux/`.

Run the result with:

```bash
./dist/kimi-linux/run-kimi-native.sh
```

The builder prints the checksum of the supplied installer. Compare it with the official download source before continuing.

## Desktop shortcut

```bash
install -Dm644 dist/kimi-linux/kimi-native.desktop ~/.local/share/applications/kimi-native.desktop
```

The first run may require Electron's `chrome-sandbox` helper to be root-owned with mode `4755`; the launcher prints the exact command if needed. This is a system security setting, so inspect it before applying it.

## Limitations

This is a community compatibility build. Kimi may change its private bundle layout or services without notice. Windows-only native features such as global input, OCR, and screen capture are not guaranteed. Sign-in, chat, Work setup, command execution, and file operations have been tested on one Linux system; every distribution and desktop environment still needs separate testing.

## License

The glue scripts in this repository are MIT licensed. Kimi, Electron, and bundled third-party components retain their own licenses and notices. See `THIRD-PARTY-NOTICES.md`.

