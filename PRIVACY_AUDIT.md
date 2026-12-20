# Google-service and background-network audit

## Required policy

The browser must not sign in to Google, sync with Google, use Google analytics/ads, contact Google's component updater, provision Widevine through Google, use Google Translate, use Google search suggestions, or fall back to Google push services.

The Chromium codebase is Google-origin open source; that is different from enabling Google services.

## Known upstream network paths that must be removed

The pinned Bare upstream documents these browser-owned paths:

- Component updater: update.googleapis.com and edgedl.me.gvt1.com.
- Android Widevine pre-provisioning: www.googleapis.com/certificateprovisioning.
- Optional Google Translate and Google search engine integrations.
- Chrome Web Store pages and extension update metadata.
- Google push fallback and other user-triggered Google help/payment integrations.

Reference: https://github.com/BareBrowser/bare-browser/blob/main/docs/network-behaviour.md

## Current status

The initial GN configuration disables reporting, uses Chromium branding, disables proprietary codecs, and does not provide Google API keys. These settings alone do not prove that every Google endpoint is unreachable.

Before release, add source-level patches for the component updater and Widevine pre-provisioning, remove Google-only UI integrations, then capture a clean-profile network trace on Android. The test must cover first launch, idle, tab navigation, downloads, extension install/update, backgrounding, and reboot.

A release must fail its privacy gate if any browser-owned request reaches a Google service domain. User navigation to a website is separate; a page may itself embed third-party resources.
