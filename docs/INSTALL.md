# Install

## Requirements

- Your own server (VPS or dedicated server)
- Ubuntu 22.04 or Ubuntu 24.04
- Root or sudo access
- A domain name pointing to your server (recommended, for TLS)

## Recommended: installer script

Download the installer, inspect it, then run it — never pipe a remote
script straight into a shell:

```bash
curl -fsSLO https://raw.githubusercontent.com/CleanPanel/CleanPanel/main/install.sh
less install.sh
sudo bash install.sh
```

Options: `sudo DOMAIN=panel.example.com bash install.sh`,
`sudo PANEL_PORT=8443 bash install.sh`, and pinning a release with
`sudo CLEANPANEL_VERSION=1.1.3 bash install.sh`.

The installer SHA256-verifies every artifact it downloads (CleanPanel,
Xray, sing-box, acme.sh) against the release's published checksum asset
(`.sha256`/`.dgst`/checksums file) or the GitHub release asset digest
before installing or executing it. If no checksum source exists it
aborts (fail-closed); `ALLOW_UNVERIFIED=1` overrides a missing checksum
only and is insecure — a checksum mismatch always aborts. Xray and
sing-box are pinned to specific versions (override with `XRAY_VER` /
`SINGBOX_VER`); there is no silent fallback to "latest".

## Manual steps

1. Update the server packages:

   ```bash
   sudo apt update && sudo apt upgrade -y
   ```

2. Download the latest release binary from the
   [Releases](../../releases) page of this repository.

3. Place the binary in the install directory and make it executable:

   ```bash
   sudo install -m 755 cleanpanel /usr/local/bin/cleanpanel
   ```

   Adjust the path if your install directory is different.

4. Start the panel service:

   ```bash
   sudo systemctl start cleanpanel
   sudo systemctl enable cleanpanel
   ```

5. Open the web dashboard in your browser and log in with the admin
   credentials shown on first run.

6. Change the default admin credentials immediately after the first login.

## After Installation

- Set up TLS (HTTPS) for the dashboard.
- Create your first user and inbound from the dashboard.
- Keep a backup of your panel data and settings.

## Troubleshooting

- If the dashboard does not open, check the service status:

  ```bash
  sudo systemctl status cleanpanel
  ```

- If the service fails to start, check the logs:

  ```bash
  sudo journalctl -u cleanpanel -n 100
  ```
