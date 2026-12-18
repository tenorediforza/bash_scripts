#!/usr/bin/env bash
# https://musescore.org/en/node/388271
set -euo pipefail
# Allows for use as a cron job
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# Run with sudo ./manually_update_musescore.sh
if [[ $EUID -ne 0 ]]; then
  echo "ERROR: This script must be run with sudo or as root."
  exit 1
fi

echo "Installing Musescore"

# Using github api, supposedly more consistent and less brittle
DOWNLOAD_URL=$(curl -s https://api.github.com/repos/musescore/MuseScore/releases/latest \
  | jq -r '.assets[]
  | select(.name | test("x86_64.AppImage$"))
  | .browser_download_url')


if [[ -z "$DOWNLOAD_URL" ]]; then
  echo "ERROR: Could not find AppImage in latest release"
  exit 1
fi

echo "Downloading MuseScore from:"
echo "    $DOWNLOAD_URL"

TMP_DIR=$(mktemp -d /tmp/musescore.XXXXXX)
# Deletes temp dir on exit no matter how it exits
trap 'rm -rf "$TMP_DIR"' EXIT

INSTALL_PATH="$TMP_DIR/musescore"
echo "Downloading Musescore to:"
echo "    $INSTALL_PATH"

curl -fL -o "$INSTALL_PATH" "$DOWNLOAD_URL"
chmod 0755 "$INSTALL_PATH"

# Install system-wide. Auto-moves it to /usr/local/bin/
"$INSTALL_PATH" install

# Uninstall musescore: sudo musescore uninstall 
# https://musescore.org/en/node/388271
