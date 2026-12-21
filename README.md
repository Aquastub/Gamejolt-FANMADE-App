# GitHub Android App (Unofficial)

An unofficial Android app shell for the live GitHub website, built with Capacitor. It uses GitHub's own mobile-responsive interface and account sign-in rather than reimplementing GitHub's services.

## Features

- Browse GitHub repositories, profiles, issues, pull requests, discussions, and gists.
- Sign in using GitHub's website inside the app.
- Open GitHub and Gist links in the app when Android routes them here.
- Hardware Back navigates the current web session before leaving the app.
- Native Android downloads are saved to the public **Download** folder.
- Android Download Manager displays progress and completion notifications.
- WebView cookies, user-agent, and referring page are forwarded for supported authenticated HTTP(S) downloads.
- GitHub Actions builds a debug APK on pushes to `master` and manual workflow runs.

## Downloads

Normal HTTP/HTTPS downloads initiated by GitHub pages are passed to Android Download Manager and saved in:

```
Internal storage/Download/
```

This includes many repository archives and release assets. Android handles the public Downloads directory, so the app does not request broad storage permissions.

Some GitHub download flows may use browser-generated `blob:` URLs, redirects, or authentication mechanisms that Android Download Manager cannot reuse. Those flows may need additional native handling; test private release assets separately.

## Build Android

Requirements: Node.js 20, Java 17, Android SDK/Gradle tooling.

```bash
npm install
npx cap add android
```

Copy the native integration classes into the package directory:

```bash
mkdir -p android/app/src/main/java/com/aquastub/github
cp android-snippets/MainActivity.java android/app/src/main/java/com/aquastub/github/
cp android-snippets/SiteWebViewClient.java android/app/src/main/java/com/aquastub/github/
npx cap sync android
npx cap open android
```

The workflow performs these steps automatically and uploads a debug APK.

## Download the APK

Open **Actions → Build GitHub Android APK → latest successful run → Artifacts → github-android-debug-apk**.

## Important

- This is a fan-made, unofficial client and is not affiliated with, endorsed by, or sponsored by GitHub, Inc.
- GitHub's website and services remain subject to GitHub's terms and policies.
- GitHub does not host this app's Android Digital Asset Links file. The included intent filter can register GitHub links as a possible app handler, but automatic link verification cannot be enabled by this repository alone.
- The app loads GitHub live, so website changes or security policies can affect compatibility.
