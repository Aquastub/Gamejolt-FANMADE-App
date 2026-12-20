# Google-service and background-network audit

## Required policy

The browser must not sign in to Google, sync with Google, use Google analytics/ads, contact Google's component updater, provision Widevine through Google, use Google Translate, use Google search suggestions, or fall back to Google push services.

The Chromium codebase is Google-origin open source; that is different from enabling Google services.

## Upstream network paths

The pinned Bare upstream documents these browser-owned paths:

- Component updater: update.googleapis.com and edgedl.me.gvt1.com.
- Android Widevine pre-provisioning: www.googleapis.com/certificateprovisioning.
- Optional Google Translate and Google search engine integrations.
- Chrome Web Store pages and extension update metadata.
- Google push fallback and other user-triggered Google help/payment integrations.

Reference: https://github.com/BareBrowser/bare-browser/blob/main/docs/network-behaviour.md

## Project patches added

The project patch set currently:

- Appends Chromium's disable-component-update switch before browser startup.
- Disables the MediaDrm pre-provisioning feature and its startup variant.
- Removes the Widevine key-system mapping from Android's MediaDrm bridge.
- Uses Chromium branding, disables reporting, and disables proprietary codecs in GN configuration.
- Does not provide Google API keys or account credentials.

Removing the Widevine key-system mapping intentionally means DRM-protected Widevine media will not play. The browser must not silently provision a Widevine origin identifier.

## Still required before release

The following must be removed, disabled, or proven to make no browser-owned network requests:

- Google Translate UI and translation requests.
- Google search suggestions and Google as a bundled search-engine choice.
- Chrome Web Store-specific UI and extension update integration. Local CRX/ZIP and unpacked installs remain the supported installation path.
- Google push fallback and any Google account/autofill hooks.
- Help, payment-address, favicon, metrics, and other optional Google endpoints listed by upstream.
- Any remaining background requests to Google-owned domains.

A clean-profile network capture is required on an Android device. Cover first launch, idle, tab navigation, downloads, extension installation/update, backgrounding, and reboot. A static source scan is not sufficient.

A release must fail its privacy gate if any browser-owned request reaches a Google service domain. User navigation to a website is separate; a page may itself embed third-party resources.
