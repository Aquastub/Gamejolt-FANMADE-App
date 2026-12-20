# GameJolt Browser for Android

An Android-first Chromium browser with GameJolt as its default start page and a real desktop-style extension runtime.

**Status:** engine migration and privacy hardening in progress. No APK has been built or verified from this repository yet.

## Product requirements

- Android only; no Capacitor WebView wrapper.
- Chromium/Blink/V8 engine, not Android System WebView.
- Real browser extensions: installation, execution, content scripts, extension pages/popups, permissions, storage, and background execution.
- No Google account, Google sign-in, Google sync, Google Web Store dependency, Google analytics, or advertising trackers.
- No bundled analytics or advertising SDKs.
- GameJolt is the default home page, not the only site the browser can open.
- Extension packages are installed from local CRX/ZIP files or unpacked folders.
- Browser data remains local unless the user explicitly visits a site or chooses an import/export action.

Chromium is open-source software originally developed by Google. A Chromium-based browser cannot honestly be described as having no Google-origin code. The target is no Google services, account integration, telemetry, or background Google network requests.

## Engine

The initial engine base is [Bare Browser](https://github.com/BareBrowser/bare-browser), a de-Googled Android Chromium patch series with real desktop extension support. Its source build pins Chromium 159.0.8154.112 and documents installation from local CRX files or unpacked folders.

Bare is BSD-3-Clause. Its upstream build bundles uBlock Origin under GPL-3.0 as a separate, unmodified extension. Chromium and all other third-party components retain their own licenses. See THIRD_PARTY_NOTICES.md.

## Privacy hardening

Project patch 0001 now disables Chromium's component updater and removes the Android Widevine key-system registration. It also disables MediaDrm pre-provisioning. The build configuration uses Chromium branding, disables reporting, disables proprietary codecs, and supplies no Google API keys.

These are source-level changes, not yet verified runtime results. A clean-profile network capture is still required before release. The upstream network-behaviour report lists other optional or user-triggered Google integrations that must remain disabled or be removed. See PRIVACY_AUDIT.md.

## Extension compatibility

The upstream Chromium Android build provides a real extension runtime rather than a JavaScript-only imitation. The compatibility contract and test requirements are in extension-compat/README.md.

No API is marked fully compatible until it passes tests in this fork's own APK. Desktop extension APIs that depend on desktop windows or native messaging may need Android-specific behaviour. Manifest V2 and V3 fixtures must be tested separately.

## Build

A full Chromium Android build needs Docker, an x86-64 Linux container, at least 32 GB RAM allocated to Docker, around 100 GB free disk, and several hours.

Run npm run build:android. The script fetches the pinned Bare patch series, checks out the pinned Chromium revision, applies this project's privacy patches, and builds an arm64 test APK. The test artifact is signed with Chromium's public debug key and is not suitable for production release.

See the upstream build guide at https://github.com/BareBrowser/bare-browser/blob/main/docs/build-from-source.md.

## Release gates

- [ ] Build the APK successfully from this branch.
- [ ] Test local CRX and unpacked extension installation on Android.
- [ ] Pass Manifest V2 and V3 extension fixture suites.
- [ ] Verify extension permission prompts, background execution, popups, storage, and tab APIs.
- [ ] Audit browser-owned outbound traffic on a fresh profile.
- [ ] Verify there are no Google account, telemetry, updater, Widevine, or push-service requests.
- [ ] Rebrand all visible Bare/Chromium product strings to GameJolt Browser.

A site the user deliberately opens can still contact its own Google-hosted resources. The privacy audit concerns browser-owned background traffic and integrations.

## Legacy wrapper

The Capacitor configuration, iOS snippets, Android WebView snippets, and injected GameJolt page script have been removed from this branch. The new build is an Android Chromium browser, not a website wrapper.

## License

The original wrapper code was MIT-licensed. The Bare patch series is BSD-3-Clause, uBlock Origin is GPL-3.0, Chromium components have their own licenses, and the build must preserve all notices. See THIRD_PARTY_NOTICES.md.
