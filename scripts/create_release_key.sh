#!/usr/bin/env bash
# Creates the Android release key and android/key.properties. Run it once.
# You type the password; it is not printed or passed on a command line.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
keystore="${KEYSTORE:-$HOME/.android/cubie-release.jks}"
properties="${PROPERTIES:-$root/android/key.properties}"
keytool="$(command -v keytool || true)"
[ -n "$keytool" ] || { echo "keytool not found: install a JDK" >&2; exit 1; }

for existing in "$keystore" "$properties"; do
    if [ -e "$existing" ]; then
        echo "$existing already exists. Not replacing it." >&2
        exit 1
    fi
done

read -rsp "New key password (6+ characters): " password; echo
read -rsp "Type it again: " again; echo
[ "$password" = "$again" ] || { echo "The passwords differ." >&2; exit 1; }
[ "${#password}" -ge 6 ] || { echo "Too short." >&2; exit 1; }

mkdir -p "$(dirname "$keystore")"
umask 077
CUBIE_KEY_PASSWORD="$password" "$keytool" -genkeypair -keystore "$keystore" -storetype PKCS12 \
    -alias cubie -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Cubie" \
    -storepass:env CUBIE_KEY_PASSWORD

# Backslashes are escape characters in a .properties file
escaped="${password//\\/\\\\}"
printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=cubie\nkeyPassword=%s\n' \
    "$keystore" "$escaped" "$escaped" > "$properties"

echo
echo "Created $keystore"
echo "Created $properties"
echo "Back up the key file and the password. Without both you cannot update the app."
