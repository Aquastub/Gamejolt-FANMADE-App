# GameJolt Capacitor Wrapper

A native shell (Android/iOS) that wraps the live GameJolt website (`https://gamejolt.com`)
in a Capacitor WebView, so it installs and feels like a native app.

**Scope note:** this wraps the *live* site rather than re-implementing GameJolt's
actual platform. GameJolt's real frontend/backend is proprietary and closed-source,
so it can't be recreated wholesale — but the standard, working way to turn any
website into an installable app is exactly this pattern: a thin native container
that loads the real site, handles the native back button, splash screen, status
bar, and (optionally) push notifications / deep links.

## What's here

```
gamejolt-wrapper/
├── package.json              # Capacitor deps
├── capacitor.config.ts       # points the WebView at gamejolt.com + allowed domains
├── tsconfig.json             # lets capacitor.config.ts load
├── www/
│   ├── index.html            # offline fallback page only (real content loads live)
│   └── injected.js           # builds a mobile search box + patches CSS at runtime (see below)
├── android-snippets/
│   ├── MainActivity.java     # hardware back-button, loads incoming App Link URLs, wires up SiteWebViewClient
│   ├── SiteWebViewClient.java # injects injected.js after every page load
│   ├── intent-filter.xml     # AndroidManifest.xml snippet for gamejolt.com links
│   └── assetlinks.json       # Digital Asset Links template (see "Deep linking" below)
├── ios-snippets/
│   ├── MainViewController.swift           # injects injected.js via WKUserScript
│   ├── AppDelegate-additions.swift        # loads incoming Universal Link URLs
│   ├── App.entitlements-addition.xml      # Associated Domains capability
│   └── apple-app-site-association.json    # AASA template (see "Deep linking" below)
└── .github/workflows/
    └── build.yml             # CI: builds a debug APK on every push to main
```

## If you see "Could not find installation of TypeScript"

`capacitor.config.ts` needs TypeScript available even though there's no other
TS code in this project — it's already listed in `devDependencies`, so a plain
`npm install` should fix it. If you still hit it, install it explicitly:

```bash
npm install -D typescript
```

## Injected mobile search box

`www/injected.js` gets evaluated inside the live page at runtime — neither
platform edits any GameJolt file, they add behavior on top after each load.

**Why this exists:** at phone widths, GameJolt's navbar renders
`<div class="navbar-center"><div class="-search"></div></div>` —
completely empty. Their search widget isn't hidden by CSS at that width, it
simply never gets mounted there, so no stylesheet override can reveal
something that was never created (this is why an earlier CSS-only attempt at
this didn't do anything). Instead, `injected.js` builds a small, self-contained
`<form>`/`<input>` and drops it into that empty container, submitting to
GameJolt's own public search page — `/search?q=...`, the same target their
homepage's JSON-LD `SearchAction` advertises. If GameJolt's own widget *is*
present (wider widths, or if they change mobile behavior later), the script
detects that and leaves it alone. Since GameJolt is a client-rendered SPA
(content mounts/unmounts without full page loads as you navigate), a
`MutationObserver` keeps re-checking and re-inserts the box whenever needed.

- **Android**: `SiteWebViewClient.java` reads `injected.js` from the app's
  assets and evaluates it in `onPageFinished`.
- **iOS**: `MainViewController.swift` registers it as a `WKUserScript` that
  re-runs on every navigation.

Both read from the *same* `www/injected.js` — edit that one file and both
platforms pick it up next build.

**Setup (Android):** copying `MainActivity.java` and `SiteWebViewClient.java`
(step 4 below) is all that's needed.

**Setup (iOS):** in Xcode, open `ios/App/App/Base.lproj/Main.storyboard`,
select the Bridge View Controller, and in the Identity Inspector change its
Custom Class from `CAPBridgeViewController` to `MainViewController`. Then add
`ios-snippets/MainViewController.swift` to the project (drag it into
`ios/App/App/`, make sure "Copy items if needed" and the App target are
checked).

**Heads up:** the selector this looks for (`.navbar-center .-search`) and the
search endpoint (`/search?q=`) are both taken from GameJolt's current markup
and their own advertised `SearchAction` — not guaranteed to stay put. If
GameJolt changes their navbar structure, `injected.js`'s selector would need
updating to match.

## Deep linking: opening the app from a gamejolt.com link in the browser

This is the part worth reading carefully — there's a hard technical limit here
that no code can work around.

**Why:** Android App Links and iOS Universal Links both require a small JSON
verification file to be hosted directly on the target domain:
- Android: `https://gamejolt.com/.well-known/assetlinks.json`
- iOS: `https://gamejolt.com/.well-known/apple-app-site-association`

Only whoever controls `gamejolt.com`'s web server can put a file there. Since
this is a fan-made wrapper, **you can't host that file yourself**, and there's
no client-side trick that substitutes for it — it's how both platforms confirm
"the domain owner actually approved this app for their links." Without it,
Apple's Universal Links won't work at all, no exceptions.

**What's included, and what actually happens with each:**

| Platform | What's set up | Effect without GameJolt's cooperation |
|---|---|---|
| Android | `intent-filter.xml` + `MainActivity.java` handling | App registers as a possible handler for gamejolt.com links. `autoVerify` will silently fail (no assetlinks.json to check), so Android won't switch automatically — but users can manually opt in per-device (see below). |
| iOS | `AppDelegate-additions.swift` + entitlements + AASA template | Nothing happens — iOS requires the AASA file to be live on the real domain before it'll even attempt Universal Links. There's no manual per-user override on iOS like there is on Android. |

**Manual opt-in on Android (works today, no cooperation needed):** once a user
installs your app, they can tell Android to route gamejolt.com links to it via
*Settings → Apps → [your app] → Open by default → Add link → check
gamejolt.com*. It's a few taps, and you can walk users through it in your
app's onboarding, but it can't be automated or defaulted-on.

**If you want the fully automatic version:** reach out to GameJolt and ask
them to host `assetlinks.json` / `apple-app-site-association` pointing at your
app's package ID and signing certificate. Some sites are open to this for fan
apps; others aren't — worth checking their stance (and their ToS, per the note
below) before building a UX around it.

**A workaround some wrapper apps use instead:** distribute your own short
domain (e.g. `gamejolt.yourdomain.com`) that you *do* control, host the
verification files there, and share that link instead of gamejolt.com's own
URLs. It only redirects links you hand out yourself though — it still can't
intercept someone else clicking an actual `gamejolt.com` link elsewhere.

## Build it yourself

This sandbox has no network access, so the actual `npm install` / native SDK
downloads need to run on your machine. Steps:

```bash
# 1. Install dependencies
npm install

# 2. Add native platforms (downloads Android/iOS project templates)
npx cap add android
npx cap add ios      # macOS + Xcode only

# 3. Sync config + plugins into the native projects
npx cap sync

# 4. Wire up the back-button, App Link handling, and CSS injection (Android)
#    Copy both files into:
#    android/app/src/main/java/com/example/gamejoltwrapper/
cp android-snippets/MainActivity.java android/app/src/main/java/com/example/gamejoltwrapper/
cp android-snippets/SiteWebViewClient.java android/app/src/main/java/com/example/gamejoltwrapper/
#    Then merge android-snippets/intent-filter.xml into the <activity> block
#    in android/app/src/main/AndroidManifest.xml, and add
#    android:launchMode="singleTask" to that same <activity> tag.

# 5. (Optional, Android) get your app's signing certificate fingerprint —
#    needed only if GameJolt agrees to host assetlinks.json for you:
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey \
  -storepass android -keypass android | grep SHA256

# 6. (Optional, iOS) in Xcode: App target → Signing & Capabilities →
#    + Capability → Associated Domains → add "applinks:gamejolt.com".
#    Add AppDelegate-additions.swift's method into ios/App/App/AppDelegate.swift.

# 7. (iOS CSS injection) drag ios-snippets/MainViewController.swift into
#    ios/App/App/ in Xcode (check "Copy items if needed" + the App target).
#    Then in Main.storyboard, select the Bridge View Controller and change
#    its Custom Class (Identity Inspector) from CAPBridgeViewController to
#    MainViewController.

# 8. Open in the native IDE to run/build
npx cap open android   # Android Studio
npx cap open ios       # Xcode
```

## CI (GitHub Actions)

`.github/workflows/build.yml` builds a debug APK automatically on every push
to `main` (or manually via the "Run workflow" button). It installs deps, adds
the Android platform, copies in `MainActivity.java` and
`SiteWebViewClient.java`, merges the App Link `intent-filter` into the
generated `AndroidManifest.xml`, syncs Capacitor, and runs a Gradle build. The
resulting `app-debug.apk` is attached to the run under **Actions → (the
run) → Artifacts** — no local Android Studio setup needed just to try a build.

iOS builds aren't included since they require a macOS runner (`macos-latest`)
and a signing certificate/provisioning profile — set that up separately if
you need it, using `xcodebuild` in place of the Gradle step.

## Customizing

- **App id / name**: edit `appId` / `appName` in `capacitor.config.ts` before
  running `cap add`, since native project package names are generated from these.
- **Icons/splash**: use `@capacitor/assets` (`npx @capacitor/assets generate`)
  with your own icon.png / splash.png — don't ship GameJolt's own logo/branding
  unless you have rights to use it.
- **Allowed domains**: `allowNavigation` in the config lists domains the WebView
  can load in-app (site, CDN, OAuth login, Stripe checkout). Add more if a
  feature you use redirects elsewhere.
- **Push notifications / deep links**: not included here — GameJolt doesn't
  expose a public push API, so this wrapper is browsing-only.

## Before publishing

Wrapping someone else's website in your own app and distributing it on an app
store can run into their Terms of Service and trademark policies (using their
name/logo, monetizing their content, etc.) — check GameJolt's ToS or reach out
to them directly if you plan to publish this rather than use it personally.
