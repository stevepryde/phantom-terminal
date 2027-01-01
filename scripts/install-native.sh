#!/usr/bin/env bash
# Build Phantom Terminal with the pinned Blood toolchain and install it
# locally. Run blood pkg fetch once to populate the dependency cache.
#
# It installs WHAT IS CHECKED OUT and never touches git: update with your normal
# workflow (`git pull`, switch branches) first, then run this. Phantom ships no
# network auto-updater on purpose - rebuilding from source is the update path.
#
# macOS:
#   - Assembles a "Phantom Terminal.app" bundle around the `phantom` binary,
#     using the app icon at assets/icons/icon.icns.
#   - Ad-hoc signs it (codesign -s -) for local use.
#   - Installs to /Applications/Phantom Terminal.app (override with INSTALL_DIR).
#   - Links the bundled CLI to ~/.local/bin/phantom (override with
#     CLI_INSTALL_DIR) when that path is free or already Phantom-owned.
#   - Also writes a drag-to-Applications .dmg to target/native-bundle/ (--no-dmg
#     to skip). Built with the built-in hdiutil - no network, no extra tooling.
#
# Linux:
#   - Installs the `phantom` binary, the icon, and a .desktop entry under
#     ~/.local (override the binary dir with INSTALL_DIR).
#
# Usage:
#   ./scripts/install-native.sh                  # build release, install
#   ./scripts/install-native.sh --no-install     # build only, leave in target/
#   ./scripts/install-native.sh --no-dmg         # macOS: skip the .dmg artifact
#
# Env overrides:
#   INSTALL_DIR=~/Applications ./scripts/install-native.sh   # install elsewhere
set -euo pipefail

note() { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

# Resolve repo root (this script lives in <root>/scripts).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT_DIR"

INSTALL=1
DMG=1
for arg in "$@"; do
  case "$arg" in
    --no-install) INSTALL=0 ;;
    --no-dmg) DMG=0 ;;
    -h|--help) sed -n '2,30p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) die "unknown option: $arg" ;;
  esac
done

PRODUCT_NAME="Phantom Terminal"
BIN_NAME="phantom"
IDENTIFIER="com.phantom.terminal"
export BLOOD_OFFLINE=1
VERSION="$(blood --frozen pkg info phantom | awk 'NR == 1 {print $2}')"
COMMIT="$(git rev-parse --short HEAD 2>/dev/null || echo 'unknown')"
BIN_SRC="target/release/$BIN_NAME"

note "Building ${PRODUCT_NAME} v${VERSION} (${COMMIT})..."
mkdir -p target/release
blood --frozen build --release -o "$BIN_SRC"

OS="$(uname -s)"
case "$OS" in
  Darwin)
    # Keep the bundle minimum in step with the deployment target of the executable.
    MIN_MACOS="$(vtool -show-build "$BIN_SRC" | awk '$1 == "minos" { print $2 }')"
    APP_STAGE="target/native-bundle/$PRODUCT_NAME.app"
    note "Assembling ${PRODUCT_NAME}.app..."
    rm -rf "$APP_STAGE"
    mkdir -p "$APP_STAGE/Contents/MacOS" "$APP_STAGE/Contents/Resources"
    cp "$BIN_SRC" "$APP_STAGE/Contents/MacOS/$BIN_NAME"
    cp assets/icons/icon.icns "$APP_STAGE/Contents/Resources/icon.icns"
    cp LICENSE "$APP_STAGE/Contents/Resources/LICENSE"
    cp -R assets/licenses "$APP_STAGE/Contents/Resources/"
    cat > "$APP_STAGE/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleName</key>
	<string>$PRODUCT_NAME</string>
	<key>CFBundleDisplayName</key>
	<string>$PRODUCT_NAME</string>
	<key>CFBundleExecutable</key>
	<string>$BIN_NAME</string>
	<key>CFBundleIdentifier</key>
	<string>$IDENTIFIER</string>
	<key>CFBundleIconFile</key>
	<string>icon</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6</string>
	<key>CFBundleShortVersionString</key>
	<string>$VERSION</string>
	<key>CFBundleVersion</key>
	<string>$VERSION</string>
	<key>LSMinimumSystemVersion</key>
	<string>$MIN_MACOS</string>
	<key>LSApplicationCategoryType</key>
	<string>public.app-category.developer-tools</string>
	<key>NSHighResolutionCapable</key>
	<true/>
	<key>NSSupportsAutomaticGraphicsSwitching</key>
	<true/>
</dict>
</plist>
PLIST

    # Ad-hoc sign the finished bundle so it has a stable identity on this machine.
    note "Ad-hoc signing..."
    codesign --force --sign - --timestamp=none "$APP_STAGE" >/dev/null

    # Produce a .dmg artifact (drag-to-Applications layout) for archiving or
    # copying to another Mac. Pure built-in tooling (hdiutil), no network.
    if [ "$DMG" -eq 1 ]; then
      DMG_PATH="target/native-bundle/$PRODUCT_NAME-$VERSION.dmg"
      DMG_STAGE="target/native-bundle/dmg"
      note "Building ${DMG_PATH##*/}..."
      rm -rf "$DMG_STAGE" "$DMG_PATH"
      mkdir -p "$DMG_STAGE"
      ditto "$APP_STAGE" "$DMG_STAGE/$PRODUCT_NAME.app"
      ln -s /Applications "$DMG_STAGE/Applications"
      hdiutil create -volname "$PRODUCT_NAME" -srcfolder "$DMG_STAGE" \
        -ov -format UDZO "$DMG_PATH" >/dev/null
      rm -rf "$DMG_STAGE"
      note "Disk image: $DMG_PATH"
    fi

    if [ "$INSTALL" -eq 0 ]; then
      note "Build complete. Bundle left at $APP_STAGE (--no-install)."
      exit 0
    fi

    INSTALL_DIR="${INSTALL_DIR:-/Applications}"
    APP_DST="$INSTALL_DIR/$PRODUCT_NAME.app"

    note "Installing to ${APP_DST}..."
    mkdir -p "$INSTALL_DIR" 2>/dev/null || true
    if [ ! -d "$INSTALL_DIR" ] || [ ! -w "$INSTALL_DIR" ]; then
      die "$INSTALL_DIR is not writable. Re-run with INSTALL_DIR=\"\$HOME/Applications\" or use sudo."
    fi
    # Prepare the complete bundle before replacing the old one. A running
    # terminal keeps its open executable and shells until the user quits.
    replacement="$(mktemp -d "$INSTALL_DIR/.phantom.XXXXXXXX")"
    ditto "$APP_STAGE" "$replacement/new.app"
    if [ -e "$APP_DST" ] || [ -L "$APP_DST" ]; then
      mv "$APP_DST" "$replacement/old.app"
    fi
    if ! mv "$replacement/new.app" "$APP_DST"; then
      if [ -e "$replacement/old.app" ] || [ -L "$replacement/old.app" ]; then
        mv "$replacement/old.app" "$APP_DST"
      fi
      die "Could not install the new application."
    fi
    rm -rf "$replacement"

    CLI_INSTALL_DIR="${CLI_INSTALL_DIR:-$HOME/.local/bin}"
    cli_dst="$CLI_INSTALL_DIR/$BIN_NAME"
    cli_target="$APP_DST/Contents/MacOS/$BIN_NAME"
    mkdir -p "$CLI_INSTALL_DIR"
    if [ -L "$cli_dst" ]; then
      existing_target="$(readlink "$cli_dst")"
      case "$existing_target" in
        *"/$PRODUCT_NAME.app/Contents/MacOS/$BIN_NAME")
          ln -sfn "$cli_target" "$cli_dst"
          note "Updated CLI link: $cli_dst"
          ;;
        *) warn "$cli_dst is an unrelated symlink; leaving it unchanged." ;;
      esac
    elif [ -e "$cli_dst" ]; then
      warn "$cli_dst already exists and is not a Phantom app link; leaving it unchanged."
    else
      ln -s "$cli_target" "$cli_dst"
      note "Installed CLI link: $cli_dst"
    fi

    note "Done. Launch with: open -a \"$PRODUCT_NAME\""
    case ":$PATH:" in *":$CLI_INSTALL_DIR:"*) ;; *) warn "$CLI_INSTALL_DIR is not on your PATH.";; esac
    ;;

  Linux)
    if [ "$INSTALL" -eq 0 ]; then
      note "Build complete. Binary left at $BIN_SRC (--no-install)."
      exit 0
    fi

    INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"
    mkdir -p "$INSTALL_DIR"
    bin_dst="$(cd "$INSTALL_DIR" && pwd)/$BIN_NAME"
    case "$bin_dst" in
      *'='*|*[[:cntrl:]]*) die "Choose a Linux install path without '=' or control characters." ;;
    esac
    note "Installing binary to ${bin_dst}..."
    install -m 0755 "$BIN_SRC" "$bin_dst"

    data_dir="${XDG_DATA_HOME:-$HOME/.local/share}"
    applications_dir="$data_dir/applications"
    mkdir -p "$applications_dir" "$data_dir/licenses/phantom/blood"
    install -m 0644 LICENSE "$data_dir/licenses/phantom/"
    install -m 0644 assets/licenses/blood/* "$data_dir/licenses/phantom/blood/"

    # Install the icon at every size we ship, into the hicolor theme.
    declare -A icons=(
      [32x32]="assets/icons/32x32.png"
      [64x64]="assets/icons/64x64.png"
      [128x128]="assets/icons/128x128.png"
      [512x512]="assets/icons/icon.png"
    )
    for size in "${!icons[@]}"; do
      src="${icons[$size]}"
      [ -f "$src" ] || continue
      icon_dir="$data_dir/icons/hicolor/$size/apps"
      mkdir -p "$icon_dir"
      install -m 0644 "$src" "$icon_dir/$BIN_NAME.png"
    done

    # Install the .desktop entry, pointing Exec at the binary we just installed.
    desktop_dst="$applications_dir/$BIN_NAME.desktop"
    note "Installing desktop entry to ${desktop_dst}..."
    # The desktop entry parser unescapes the string once, then parses the
    # quoted command and expands percent codes. Keep the path out of sed code.
    executable=$(printf '%s\n' "$bin_dst" | sed 's/["`$\\]/\\&/g; s/\\/\\\\/g; s/%/%%/g')
    while IFS= read -r line; do
      case "$line" in
        Exec=*) printf 'Exec="%s"\n' "$executable" ;;
        *) printf '%s\n' "$line" ;;
      esac
    done < assets/linux/phantom.desktop > "$desktop_dst"
    chmod 0644 "$desktop_dst"

    if command -v update-desktop-database >/dev/null 2>&1; then
      update-desktop-database "$applications_dir" >/dev/null 2>&1 || true
    fi
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
      gtk-update-icon-cache -f -t "$data_dir/icons/hicolor" >/dev/null 2>&1 || true
    fi

    note "Done. Launch from your app menu, or run: $bin_dst"
    case ":$PATH:" in *":$INSTALL_DIR:"*) ;; *) warn "$INSTALL_DIR is not on your PATH.";; esac
    ;;

  *)
    die "unsupported platform '$OS' - the binary is at $BIN_SRC; install it manually."
    ;;
esac
