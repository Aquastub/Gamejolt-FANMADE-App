#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE_DIR="${ENGINE_DIR:-"$ROOT/.engine/android-titanium-browser"}"
ENGINE_REPO="${ENGINE_REPO:-https://github.com/jqssun/android-titanium-browser.git}"
ENGINE_REF="${ENGINE_REF:-main}"
APP_ID="${APP_ID:-com.aquastub.gamejoltbrowser}"

mkdir -p "$(dirname "$ENGINE_DIR")"

if [[ ! -d "$ENGINE_DIR/.git" ]]; then
  git clone --recurse-submodules --depth 1 --branch "$ENGINE_REF" "$ENGINE_REPO" "$ENGINE_DIR"
else
  git -C "$ENGINE_DIR" fetch --tags --prune origin
  git -C "$ENGINE_DIR" checkout "$ENGINE_REF"
  git -C "$ENGINE_DIR" submodule update --init --recursive
fi

ARGS="$ENGINE_DIR/args.gn"
if [[ ! -f "$ARGS" ]]; then
  echo "Could not find upstream args.gn at $ARGS" >&2
  exit 1
fi

# Set this fork's Android application ID. Do not add Google API credentials.
python3 - "$ARGS" "$APP_ID" <<'PY'
from pathlib import Path
import re, sys
path = Path(sys.argv[1])
app_id = sys.argv[2]
if not re.fullmatch(r"[A-Za-z][A-Za-z0-9_]*(?:\.[A-Za-z][A-Za-z0-9_]*)+", app_id):
    raise SystemExit("APP_ID is not a valid Android application ID")
text = path.read_text()
text, count = re.subn(
    r'(?m)^chrome_public_manifest_package\s*=\s*"[^"]*"',
    f'chrome_public_manifest_package = "{app_id}"',
    text,
    count=1,
)
if count != 1:
    raise SystemExit("Unable to locate chrome_public_manifest_package in upstream args.gn")
# Keep placeholder values only if the Chromium GN build requires the variables;
# this project does not configure Google service endpoints or OAuth clients.
text = re.sub(r'(?m)^google_api_key\s*=.*$', 'google_api_key = ""', text)
text = re.sub(r'(?m)^google_default_client_id\s*=.*$', 'google_default_client_id = ""', text)
text = re.sub(r'(?m)^google_default_client_secret\s*=.*$', 'google_default_client_secret = ""', text)
path.write_text(text)
PY

cat <<EOF
Engine source prepared at: $ENGINE_DIR
Application ID: $APP_ID

Next:
  1. Review the upstream GPL-2.0 notices and all upstream patches.
  2. Build on a Linux host with the Chromium Android toolchain and sufficient disk.
  3. Verify that no Google service endpoints or telemetry are enabled in the resulting binary.
  4. Test extension install, runtime execution, permissions, and browser navigation on a real Android device.

This bootstrap intentionally does not report a successful APK build. The upstream build system must be completed and tested before release artifacts are published.
EOF
