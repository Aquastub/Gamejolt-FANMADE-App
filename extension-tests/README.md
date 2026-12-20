# Extension runtime smoke tests

These unpacked extensions exercise the browser's native Chromium extension runtime. They are local test fixtures, not mock extension screens.

## Load the fixtures

1. Build and install the Android browser APK.
2. Open the browser's extension management page.
3. Enable developer mode and choose Load unpacked.
4. Select the mv3-smoke folder, then repeat with mv2-smoke if the engine build supports Manifest V2.
5. Open https://example.com and open each extension popup.

## Expected results

- The extension installs and appears in the extension manager.
- The popup opens and displays the extension runtime ID, active tab URL, and persisted storage value.
- The content script adds a data attribute to the page root.
- The background context receives the content-script message and records it in extension storage.
- Reloading the browser does not erase the stored install marker.

The MV2 and MV3 fixtures are separate because passing one manifest version does not prove compatibility with the other. Record failures against the relevant API and Chromium revision; do not mark an API as supported merely because the extension installs.
