#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
INSTALL_DIR="${INSTALL_DIR:-/usr/local/bin}"
RELEASE_URL="${RELEASE_URL:-https://github.com/nimbasms/nimbasms-cli/releases/latest/download}"

fail() {
    echo -e "${RED}$1${NC}" >&2
    exit 1
}

download() {
    curl -fL --proto '=https' --tlsv1.2 --progress-bar "$RELEASE_URL/$1" -o "$TEMP_DIR/$1" \
        || fail "Failed to download $1"
}

sha256() {
    if command -v sha256sum >/dev/null; then
        sha256sum "$1"
    else
        shasum -a 256 "$1"
    fi | cut -d ' ' -f 1
}

main() {
    echo "╔═══════════════════════════════════════╗"
    echo "║       Nimba SMS CLI Installer         ║"
    echo "╚═══════════════════════════════════════╝"

    case "$(uname -m)" in
        x86_64) arch="amd64" ;;
        arm64 | aarch64) arch="arm64" ;;
        *) fail "Unsupported architecture: $(uname -m)" ;;
    esac
    case "$(uname -s)" in
        Darwin) binary="nimbasms-darwin-$arch" ;;
        Linux) binary="nimbasms-linux-$arch" ;;
        *) fail "Unsupported operating system: $(uname -s)" ;;
    esac

    TEMP_DIR=$(mktemp -d)
    trap 'rm -rf "$TEMP_DIR"' EXIT

    echo -e "${YELLOW}Downloading Nimba SMS CLI...${NC}"
    download "$binary"
    download SHA256SUMS

    expected=$(awk -v name="$binary" '$2 == name { print $1 }' "$TEMP_DIR/SHA256SUMS")
    if [ -z "$expected" ] || [ "$expected" != "$(sha256 "$TEMP_DIR/$binary")" ]; then
        fail "Checksum mismatch: nothing was installed"
    fi

    sudo mkdir -p "$INSTALL_DIR"
    sudo install -m 755 "$TEMP_DIR/$binary" "$INSTALL_DIR/nimbasms"

    echo -e "${GREEN}Nimba SMS CLI has been installed successfully!${NC}"
    echo -e "${YELLOW}Try 'nimbasms --help' for usage information.${NC}"
}

# Nothing runs if the download of this script is cut short.
main "$@"
