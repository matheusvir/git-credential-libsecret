# git-credential-libsecret

> ⚠️ **Experiment** — use at your own risk. Tested on Debian/Ubuntu only.

A shell script that configures git to store credentials **encrypted** in the system keyring (GNOME Keyring / libsecret), so you never need to type your username and token again.

By default, git stores credentials in plain text. This script replaces that with `git-credential-libsecret`, which keeps them encrypted on disk and locked to your login session.

## Requirements

- Debian or Ubuntu
- GNOME Keyring (or compatible Secret Service) running
- `sudo` available

## Usage

```bash
chmod +x setup.sh
./setup.sh
```

After running, do any authenticated git operation (`pull`, `push`, `clone`). Git will ask for your username and token once and save them to the keyring.

## What it does

1. Checks if the system is Debian/Ubuntu
2. Installs dependencies (`libsecret`, `make`, `gcc`) if needed
3. Compiles `git-credential-libsecret` (only if not already built)
4. Checks if the Secret Service is running on D-Bus
5. Configures git globally to use the helper
