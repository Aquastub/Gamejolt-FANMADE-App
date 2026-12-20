#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE_DIR="${ENGINE_DIR:-"$ROOT/.engine/android-titanium-browser"}"
ENGINE_REPO="${ENGINE_REPO:-https://github.com/jqssun/android-titanium-browser.git}"
ENGINE_REF="${ENGINE_REF:-main}"
APP_ID="${APP_ID:-com.aquastub.gamejoltbrowser}"
BUILD_APK="${BUILD_APK:-0}"

mkdir -p "$(dirname "$ENGINE_DIR")"

if [[ ! -d "$ENGINE_DIR/.git" ]]; then
  git clone --recurse-submodules --depth 1 --branch "$ENGINE_REF" "$ENGINE_REPO" "$ENGINE_DIR"
else
  git -C "$ENGINE_DIR" fetch --tags --prune origin
  if git -C "$ENGINE_DIR" show-ref --verify --quiet "refs/remotes/origin/$ENGINE_REF"; then
    git -C "$ENGINE_DIR" checkout -B "$ENGINE_REF" "origin/$ENGINE_REF"
  else
    git -C "$ENGINE_DIR" checkout "$ENGINE_REF"
  fi
  git -C "$ENGINE_DIR" submodule update --init --recursive
fi

ARGS="$ENGINE_DIR/args.gn"
if [[ ! -f "$ARGS" ]]; then
  echo "Could not find upstream args.gn at $ARGS" >&2
  exit 1
fi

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

# Use Chromium branding/codecs and disable reporting. No Google OAuth/API keys
# are supplied by this project.
text = re.sub(r'(?m)^ffmpeg_branding\s*=.*$', 'ffmpeg_branding = "Chromium"', text)
text = re.sub(r'(?m)^proprietary_codecs\s*=.*$', 'proprietary_codecs = false', text)
text = re.sub(r'(?m)^enable_reporting\s*=.*$', 'enable_reporting = false', text)
text = re.sub(r'(?m)^google_api_key\s*=.*$', 'google_api_key = ""', text)
text = re.sub(r'(?m)^google_default_client_id\s*=.*$', 'google_default_client_id = ""', text)
text = re.sub(r'(?m)^google_default_client_secret\s*=.*$', 'google_default_client_secret = ""', text)
path.write_text(text)
PY

if [[ "$BUILD_APK" == "1" ]]; then
  if [[ -z "${LOCAL_TEST_JKS:-}" || -z "${STORE_TEST_JKS:-}" ]]; then
    echo "BUILD_APK=1 requires LOCAL_TEST_JKS and STORE_TEST_JKS secrets (base64-encoded upstream signing inputs)." >&2
    exit 2
  fi
  chmod +x "$ENGINE_DIR/build.sh"
  (
    cd "$ENGINE_DIR"
    ./build.sh
  )
  mkdir -p "$ROOT/dist"
  find "$ENGINE_DIR/out/release" -maxdepth 1 -type f -name '*.apk' -exec cp -f {} "$ROOT/dist/" \;
  if ! compgen -G "$ROOT/dist/*.apk" >/dev/null; then
    echo "The upstream build finished without producing an APK in out/release." >&2
    exit 3
  fi
  echo "APK build completed. Artifacts are in $ROOT/dist/"
else
  echo "Chromium engine source prepared at: $ENGINE_DIR"
  echo "Set BUILD_APK=1 and provide the documented signing secrets to run the full native build."
fi
