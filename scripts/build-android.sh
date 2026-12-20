#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE_DIR="${ENGINE_DIR:-"$ROOT/.engine/bare-browser"}"
ENGINE_REPO="https://github.com/BareBrowser/bare-browser.git"
ENGINE_REF="${ENGINE_REF:-2afb464c7de2d011cf17a31bb614098304cb4922}"
APP_ID="${APP_ID:-com.aquastub.gamejoltbrowser}"
CHROMIUM_COMMIT="320e043c27115e490236803d38a3bac84239eff5"

command -v docker >/dev/null 2>&1 || { echo "Docker is required." >&2; exit 1; }
mkdir -p "$(dirname "$ENGINE_DIR")"
if [[ ! -d "$ENGINE_DIR/.git" ]]; then git clone "$ENGINE_REPO" "$ENGINE_DIR"; fi
git -C "$ENGINE_DIR" fetch --tags --prune origin
git -C "$ENGINE_DIR" checkout --detach "$ENGINE_REF"

mkdir -p "$ENGINE_DIR/exchange"
rm -f "$ENGINE_DIR/exchange/GameJoltBrowser-arm64-unsigned.apk"
rm -rf "$ENGINE_DIR/exchange/patches"
cp -R "$ENGINE_DIR/patches" "$ENGINE_DIR/exchange/patches"
rm -rf "$ENGINE_DIR/exchange/project-patches"
cp -R "$ROOT/project-patches" "$ENGINE_DIR/exchange/project-patches"
cp "$ENGINE_DIR/third_party/ublock_origin/uBlockOrigin-1.75.0.crx" "$ENGINE_DIR/exchange/"
cp "$ROOT/config/args.gn" "$ENGINE_DIR/exchange/args.gn"
python3 "$ENGINE_DIR/tools/version.py" gn arm64 > "$ENGINE_DIR/exchange/version-args.gn"
sed -i -E "s#chrome_public_manifest_package = \"[^\"]+\"#chrome_public_manifest_package = \"$APP_ID\"#" "$ENGINE_DIR/exchange/args.gn"

cat > "$ENGINE_DIR/exchange/build-in-container.sh" <<'CONTAINER'
#!/usr/bin/env bash
set -euo pipefail
CHROMIUM_COMMIT="320e043c27115e490236803d38a3bac84239eff5"
if [[ ! -d "$HOME/depot_tools" ]]; then
  git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git "$HOME/depot_tools"
fi
export PATH="$HOME/depot_tools:$PATH"
mkdir -p /work/chromium
cd /work/chromium
if [[ ! -d src/.git ]]; then fetch --nohooks android; fi
cd src
git checkout "$CHROMIUM_COMMIT"
gclient sync -D --force --reset
./build/install-build-deps.sh --android
git apply --index /exchange/patches/*.patch
git apply --index /exchange/project-patches/*.patch
mkdir -p chrome/browser/resources/bare
cp /exchange/uBlockOrigin-1.75.0.crx chrome/browser/resources/bare/ublock_origin.crx
mkdir -p out/GameJoltBrowser
cp /exchange/args.gn out/GameJoltBrowser/args.gn
cat /exchange/version-args.gn >> out/GameJoltBrowser/args.gn
gn gen out/GameJoltBrowser
autoninja -C out/GameJoltBrowser chrome_public_apk
cp out/GameJoltBrowser/apks/ChromePublic.apk /exchange/GameJoltBrowser-arm64-unsigned.apk
CONTAINER
chmod +x "$ENGINE_DIR/exchange/build-in-container.sh"

(
  cd "$ENGINE_DIR"
  ./builder.sh build
  ./builder.sh start
  ./builder.sh exec bash /exchange/build-in-container.sh
)
mkdir -p "$ROOT/dist"
cp "$ENGINE_DIR/exchange/GameJoltBrowser-arm64-unsigned.apk" "$ROOT/dist/"
echo "Test APK created at dist/GameJoltBrowser-arm64-unsigned.apk"
