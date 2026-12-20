# Extension compatibility contract

The browser uses Chromium's native extension runtime. It must not replace extension execution with injected page scripts or a decorative management screen.

## Installation and execution targets

| Capability | Target | Release gate |
|---|---|---|
| Local CRX installation | Native Chromium extension install path | Install a signed CRX and verify its ID/signature |
| Local ZIP installation | Native install flow or safe unpacking adapter | Validate archive paths and manifest |
| Unpacked extension folders | Android Storage Access Framework picker | Load, reload, disable, remove |
| Content scripts | Chromium extension runtime | Test match patterns, run timing, isolated worlds |
| Extension pages and popups | Chromium extension renderer | Open popup, interact, close, preserve state |
| Background execution | Chromium extension runtime | Test service worker/event page lifecycle |
| chrome.runtime | Native extension APIs | Messaging, connect, lifecycle, IDs |
| chrome.storage | Native extension APIs | Local persistence, quotas, change events |
| chrome.tabs | Native extension APIs | Android tab mapping and permission checks |
| chrome.permissions | Native extension APIs | Prompt, grant, revoke |
| chrome.scripting | Chromium runtime | MV3 injection and registered scripts |
| chrome.webRequest | Chromium runtime | Request observation and supported blocking behaviour |
| Declarative Net Request | Chromium runtime | Ruleset install, limits, dynamic updates |
| chrome.windows | Android adaptation | No desktop window model; map supported operations to app tabs |
| Native messaging | Not part of first Android target | Desktop host processes do not map directly to Android |

## Manifest versions

The source project describes desktop extensions running on Android, but this fork must verify Manifest V2 and Manifest V3 independently against its pinned Chromium revision. A successful uBlock Origin install alone does not prove every API is compatible.

## Repository smoke fixtures

Two unpacked test extensions are included in extension-tests/mv2-smoke and extension-tests/mv3-smoke. They exercise runtime messaging, storage, active-tab access, content scripts, popups, and the relevant background execution model. See extension-tests/README.md for device test steps.

## Acceptance tests

A release candidate must pass:

1. Install a local CRX and a ZIP package.
2. Reject malformed manifests and unsafe archive paths.
3. Inject content scripts only on matching pages.
4. Verify extension isolated worlds and messaging.
5. Open and use an extension popup.
6. Verify background worker/event-page lifecycle after tab changes and app backgrounding.
7. Verify storage survives process death and app restart.
8. Verify permission prompts, grant/revoke, and host restrictions.
9. Verify enable, disable, reload, update, and uninstall.
10. Run separate Manifest V2 and Manifest V3 fixture suites and publish the exact pass/fail matrix.

## Security model

Extensions execute third-party code and can access page content or browsing data according to their permissions. The browser must show requested permissions before installation, isolate extension storage by ID, and allow users to disable or remove an extension.

No Google Web Store is required. The first release uses user-selected local files and unpacked folders. A future non-Google catalogue must be independently reviewed and opt-in.
