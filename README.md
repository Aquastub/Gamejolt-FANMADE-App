# GameJolt Browser for Android

An Android-first, privacy-focused Chromium browser that keeps GameJolt as the default start page while providing real browser features.

> **Status:** Chromium engine migration in progress. The previous Capacitor WebView wrapper is being retired. This repository does not yet contain a verified APK.

## Product requirements

- Android only.
- Chromium/Blink/V8 engine, not Android System WebView and not a remote website wrapper.
- No Google account, Google sign-in, Google sync, Chrome Web Store dependency, Google telemetry, or Google analytics.
- No bundled analytics or advertising trackers.
- GameJolt is the default home page, not the only site the browser can open.
- Real extension runtime and management, not a decorative Extensions screen.
- Local extension installation from user-selected CRX/ZIP packages and unpacked folders where the engine supports it.
- Browser data stays local unless the user explicitly visits a site or chooses an import/export action.

Chromium is an open-source project originally developed by Google. A Chromium-based browser cannot honestly be described as having no Google-origin code. The privacy requirement here means **no Google services or Google tracking integrations** in the shipped browser.

## Engine direction

The Android engine is based on the open-source [Titanium Browser for Android](https://github.com/jqssun/android-titanium-browser), which builds Chromium for Android and includes a native extension implementation. Its upstream documentation currently describes Manifest V2 support and local CRX/ZIP or unpacked installation. It is not evidence of complete Manifest V3 parity.

The upstream project is GPL-2.0. Any distributed derivative must preserve the applicable license notices and provide corresponding source as required by that license. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

The engine is fetched at build time by `scripts/build-android.sh`; it is not replaced by a WebView. The script pins a configurable upstream ref so builds can be made reproducible.

## Extension compatibility

The browser must not claim an API works until it is implemented and tested in the native engine. The current compatibility contract is documented in [extension-compat/README.md](extension-compat/README.md).

The first engine integration target is the upstream Chromium extension runtime. The app will provide its own extension-management surface and local package-install flow; it will not require the Chrome Web Store.

## Build

A full Chromium Android build is very large and needs a Linux build host with substantial disk space, RAM, and time. It is not a normal Capacitor/Gradle-only build.

```bash
# Linux x86_64 build host
sudo apt-get update
sudo apt-get install -y git python3 curl

# Fetch the Chromium-based Android engine and apply this project's identity.
ENGINE_REF=main ./scripts/build-android.sh
```

The first build downloads Chromium and Android toolchains. Allow substantial free disk space (well over 100 GB) and several hours. The build script currently prepares the engine source/configuration; a successful signed APK is not claimed until the native build and device tests pass.

## Privacy checklist

- No OAuth or sign-in integration with Google.
- No Google account sync or Google API client credentials.
- No Chrome Web Store integration.
- No analytics SDK or advertising SDK.
- No crash-report upload unless separately designed as opt-in.
- Search engine and extension sources must be user-configurable and non-Google by default.
- Network requests must be auditable; extension code itself can still contact remote hosts according to its permissions.

## Legacy files

The old Capacitor configuration and WebView injection files are retained temporarily for historical reference only. They are not part of the new Android browser runtime and must not be used by the new build.

## License

The original wrapper code is MIT-licensed. The Chromium engine and its patches have their own licenses; see `THIRD_PARTY_NOTICES.md` and the upstream project before redistribution.
