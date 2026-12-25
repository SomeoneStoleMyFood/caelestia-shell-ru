#!/usr/bin/env bash
set -euo pipefail

VERSION="2.6.0"
TARBALL_URL="https://github.com/caelestia-dots/shell/releases/download/v${VERSION}/caelestia-shell-v${VERSION}.tar.gz"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK_DIR="$(mktemp -d)"

cleanup() {
    rm -rf "$WORK_DIR"
}
trap cleanup EXIT

for cmd in curl tar cmake ninja msgfmt fish; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Missing required command: $cmd" >&2
        exit 1
    fi
done

echo "==> Downloading caelestia-shell v${VERSION}..."
curl -fL -o "${WORK_DIR}/src.tar.gz" "$TARBALL_URL"
tar -xzf "${WORK_DIR}/src.tar.gz" -C "$WORK_DIR"

SRC_DIR="${WORK_DIR}/caelestia-shell-v${VERSION}"
mkdir -p "${SRC_DIR}/plugin/src/Caelestia/I18n/trs"
cp "${SCRIPT_DIR}/ru.po" "${SRC_DIR}/plugin/src/Caelestia/I18n/trs/ru.po"

python3 - "$SRC_DIR/plugin/src/Caelestia/I18n/CMakeLists.txt" <<'PY'
import sys
path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    text = f.read()
target = "set(po_files\n    # All .po files should go here\n)"
if target not in text:
    raise SystemExit("Could not find po_files block in CMakeLists.txt")
text = text.replace(target, "set(po_files\n    trs/ru.po\n)")
with open(path, "w", encoding="utf-8") as f:
    f.write(text)
PY

echo "==> Building caelestia-i18n with Russian translation..."
cmake -S "$SRC_DIR" -B "${SRC_DIR}/build" -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DVERSION="$VERSION" \
    -DGIT_REVISION="$(cat "${SRC_DIR}/REVISION")"
cmake --build "${SRC_DIR}/build" --target caelestia-i18n caelestia-i18nplugin

echo "==> Installing libcaelestia-i18n libraries (sudo required)..."
sudo install -m 755 "${SRC_DIR}/build/plugin/src/Caelestia/I18n/libcaelestia-i18n.so" /usr/lib/qt6/qml/Caelestia/lib/libcaelestia-i18n.so
sudo install -m 755 "${SRC_DIR}/build/qml/Caelestia/I18n/libcaelestia-i18nplugin.so" /usr/lib/qt6/qml/Caelestia/I18n/libcaelestia-i18nplugin.so

echo "==> Done! Restart caelestia-shell: pkill -x quickshell; caelestia shell -d"
