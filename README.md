# remmina-clipboard-fix

Ubuntu's `remmina` with one small patch: when a Windows RDP session puts a
screenshot (`CF_DIB`/`CF_DIBV5`) on the clipboard, Remmina offers it locally as
`image/bmp` **and now also as `image/png`**. Without it, pasting such an image
into Teams for Linux (and other Electron apps or browsers) does nothing, while
GIMP works. See [`patches/`](patches/).

A GitHub Action checks daily whether Ubuntu (noble) shipped a new `remmina`
source package. If so, it applies the patch, builds the packages and publishes
a signed apt repository on GitHub Pages. If the patch stops applying, the
build fails and an issue is opened.

## Install (Ubuntu 24.04 / Linux Mint 22)

```bash
sudo curl -fsSLo /etc/apt/keyrings/remmina-clipboard-fix.asc https://gfrhd.github.io/remmina-clipboard-fix/key.asc
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/remmina-clipboard-fix.asc] https://gfrhd.github.io/remmina-clipboard-fix stable main" | sudo tee /etc/apt/sources.list.d/remmina-clipboard-fix.list
sudo apt update && sudo apt upgrade
```

The packages carry the Ubuntu version plus `+clipboardfix1`, so they replace
the stock ones. Restart Remmina afterwards. To go back:
`sudo apt install remmina=<ubuntu version>` (see `apt policy remmina`) and
remove the list file.

Signing key fingerprint: `39FE 5341 46E9 5DBC CA96  DD2B C98B 3B51 B95C 4AA7`
(also in [`apt/key.asc`](apt/key.asc)).

## Build locally

```bash
scripts/build-in-docker.sh dist
```

Remmina is GPL-2.0-or-later; the sources are Ubuntu's, this repo only adds the patch.
