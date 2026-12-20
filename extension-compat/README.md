# Extension compatibility contract

This document is deliberately conservative: an API is not marked supported merely because a menu item exists.

## Native runtime baseline

The selected Chromium Android engine project documents a real extension runtime and Manifest V2 support. It documents loading extensions from local CRX/ZIP packages and unpacked directories. Its README does not establish full Manifest V3 compatibility.

| Capability | Initial status | Notes |
|---|---|---|
| Manifest V2 parsing and execution | Upstream engine baseline; verify in fork build | Must pass install + runtime tests |
| Local CRX/ZIP installation | Upstream engine baseline; verify in fork build | No Chrome Web Store required |
| Unpacked extension loading | Upstream engine baseline; verify in fork build | User-selected local directory |
| Content scripts | Test required | Verify matches, isolated worlds, run timing |
| Background pages / event pages | Test required | Verify suspend and wake behavior |
| `chrome.runtime` | Test required | Messaging, lifecycle, connect/sendMessage |
| `chrome.storage` | Test required | Local persistence and quota behavior |
| `chrome.tabs` | Test required | Android tab model mapping |
| `chrome.windows` | Partial by design | Android has no desktop window model |
| `chrome.permissions` | Test required | Runtime grant/revoke UX |
| `chrome.webRequest` | Test required | Blocking behavior depends on engine patches |
| Manifest V3 service workers | Not established | Do not claim compatibility until implemented and tested |
| `chrome.scripting` | Not established | MV3 API; requires native runtime support |
| Declarative Net Request | Not established | Requires native ruleset implementation |
| Native messaging | Not planned for first Android release | Android host-app bridge is not desktop native messaging |
| Chrome Web Store login/install | Explicitly excluded | No Google account or Web Store dependency |

## Acceptance tests

A release candidate must run a real extension test pack against the built APK:

1. Install a local CRX and a ZIP package.
2. Reject malformed manifests with a useful error.
3. Verify content-script injection on matching and non-matching pages.
4. Verify extension background execution and lifecycle after tab changes and app backgrounding.
5. Verify runtime messaging between popup, content script, and background context.
6. Verify storage persistence after force-stop and relaunch.
7. Verify permission prompts and revocation.
8. Verify extension disable, enable, update, and uninstall.
9. Verify that extensions cannot silently gain permissions beyond their manifest.
10. Run representative MV2 and MV3 fixtures separately; publish the exact passing matrix.

## Security model

Extensions execute third-party code and may access page content or browsing data according to their declared permissions. The browser must show requested permissions before installation, allow users to disable/remove extensions, and keep extension storage isolated by extension ID.

No extension marketplace is bundled by default. Installing an extension from a file is a user-initiated action. Remote update sources, if added later, must be configurable and must not silently install or update code without clear user control.
