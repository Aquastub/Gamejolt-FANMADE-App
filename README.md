# GameJolt Capacitor Wrapper

A fan-made Android app shell for the live Game Jolt website (`https://gamejolt.com`), built with Capacitor.

The app loads the real website in a native WebView and adds Android integration such as in-app navigation and native file downloads. It does not reimplement Game Jolt's platform or backend.

## Features

- Browse the live Game Jolt website.
- Mobile search fallback injected into the site navbar.
- Android hardware back button navigates within the website first.
- **Downloads started by the website are handled by Android Download Manager and saved in the device's public `Download` folder.**
- Download notifications show progress and completion.
- Signed-in WebView cookies are forwarded for authenticated HTTP(S) downloads when available.
- GitHub Actions builds a debug APK on pushes to `main` and manual workflow runs.

## Android downloads

When a page starts a normal HTTP or HTTPS file download, the native Android download manager receives it. Files are saved under:

```
Internal storage/Download/
```

Android displays its standard download notification, including completion. No broad storage permission is requested: Android's Download Manager manages the public Downloads directory.

This handles regular web downloads. Browser-generated `blob:` URLs and downloads that require a separate unsupported authentication flow may need additional handling.

## Repository layout

```
├── capacitor.config.ts
├── www/
│   ├── index.html
│   └── injected.js
├── android-snippets/
│   ├── MainActivity.java
│   ├── SiteWebViewClient.java
│   └── intent-filter.xml
├── ios-snippets/
└── .github/workflows/build.yml
```

## Build Android

Requirements: Node.js 20, Java 17, and Android SDK/Gradle tooling (or use the GitHub Actions workflow).

```bash
npm install
npx cap add android
```

Copy the Android integration classes into the package directory generated from `appId` (`com.aquastub.gamejolt`):

```bash
mkdir -p android/app/src/main/java/com/aquastub/gamejolt
cp android-snippets/MainActivity.java android/app/src/main/java/com/aquastub/gamejolt/
cp android-snippets/SiteWebViewClient.java android/app/src/main/java/com/aquastub/gamejolt/
```

Merge `android-snippets/intent-filter.xml` into the `.MainActivity` activity in `android/app/src/main/AndroidManifest.xml`, and set that activity's launch mode to `singleTask`. Then run:

```bash
npx cap sync android
npx cap open android
```

## GitHub Actions APK

The workflow at `.github/workflows/build.yml` builds `app-debug.apk` and uploads it as the `gamejolt-wrapper-debug-apk` artifact. Open **Actions → Build Android APK → latest successful run → Artifacts** to download it.

## Notes

- This is a fan-made wrapper, not an official Game Jolt app.
- Deep-link auto-verification requires Game Jolt to host the Android Digital Asset Links file on its own domain. The included intent filter can still be offered as a manual link handler.
- Check Game Jolt's terms and branding policies before public distribution. Use original app artwork unless you have permission to use Game Jolt branding.
