#!/usr/bin/env bash

set -euo pipefail

if ! grep -qiE "debian|ubuntu" /etc/os-release 2>/dev/null; then
    echo "Error: this script is intended for Debian/Ubuntu-based systems." >&2
    exit 1
fi

BINARY=$(find /usr -name "git-credential-libsecret" -executable -type f 2>/dev/null | head -n 1)

if [ -n "$BINARY" ]; then
    echo "Binary already exists: $BINARY"
else
    echo "Installing dependencies..."
    sudo apt-get install -y -qq git libsecret-1-0 libsecret-1-dev make gcc > /dev/null 2>&1

    LIBSECRET_SRC=$(find /usr -path "*/credential/libsecret" -type d 2>/dev/null | head -n 1)

    if [ -z "$LIBSECRET_SRC" ]; then
        echo "Error: could not find libsecret source directory." >&2
        exit 1
    fi

    echo "Compiling git-credential-libsecret..."
    make -C "$LIBSECRET_SRC" > /dev/null 2>&1

    BINARY=$(find /usr -name "git-credential-libsecret" -executable -type f 2>/dev/null | head -n 1)

    if [ -z "$BINARY" ]; then
        echo "Error: build failed, binary not found." >&2
        exit 1
    fi
fi

if ! dbus-send --session --dest=org.freedesktop.DBus --type=method_call \
    --print-reply /org/freedesktop/DBus org.freedesktop.DBus.ListNames 2>/dev/null \
    | grep -q "org.freedesktop.secrets"; then
    echo "Warning: no Secret Service (GNOME Keyring / KWallet) detected on D-Bus." >&2
    echo "Credentials will fail to persist without a running keyring daemon." >&2
    exit 1
fi

git config --global --unset-all credential.helper 2>/dev/null || true
git config --global credential.helper "$BINARY"

echo "Git credential setup complete. Helper: $BINARY"
