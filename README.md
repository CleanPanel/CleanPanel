# CleanPanel

CleanPanel is an all-in-one, self-hosted server management panel with a web dashboard for managing users, traffic and services on your own server.

Current version: **v1.1.5**

📖 [نسخه فارسی](docs/README-fa.md)

## Features

- **Multiple locations from one VPS**: clean exits in many countries from a single server
- **Clean Pool**: a reservoir of verified-clean configs by country, with
  ready reserves; degraded or long-down exits are replaced automatically
- **Telegram proxy** with sponsored proxy support
- **OpenVPN** support
- User management: create, edit, enable, disable and remove users
- Traffic and quota management per user
- Time limits and expiry dates per user
- Inbound management: create, edit and remove inbounds
- Subscription management for users (base64, Clash and sing-box formats)
- Announcements for users from the dashboard
- Cloudflare inbounds (WebSocket and XHTTP/TLS), VLESS Reality, Trojan
- Routing presets: ad-blocking, direct domestic sites, anti-leak DNS
- Health page, event log, config preview, backup snapshots with restore
- Create an inbound from a link
- Modern web dashboard (Persian + English) with traffic statistics


## What's open

The web dashboard UI (`web/`), the installer (`install.sh`), the updater
(`update.sh`) and the deploy files (`deploy/`) are open for review. The
core panel binary is closed-source.

See [docs/MOOPROXY.md](docs/MOOPROXY.md) for MooProxy setup and
[docs/COUNTRIES.md](docs/COUNTRIES.md) for supported countries.

## Support / Donations

If CleanPanel is useful to you, donations are welcome and completely voluntary. They help with development and maintenance.

- Wallet address (TRC20): TBpfUztumvm2GQnYLFbL2LXwCXBThDZyVF
- Telegram: [@chicken_amen](https://t.me/chicken_amen)

## Requirements

- Your own server (VPS or dedicated server)
- Ubuntu 22.04 or Ubuntu 24.04
- Root or sudo access
- A domain name pointing to your server (recommended, for TLS)

## Install

Download the installer, inspect it, then run it — never pipe a remote
script straight into a shell:

```bash
curl -fsSLO https://raw.githubusercontent.com/CleanPanel/CleanPanel/main/install.sh
less install.sh
sudo bash install.sh
```

The installer SHA256-verifies every artifact it downloads (CleanPanel,
Xray, sing-box, acme.sh) against the release's published checksum or the
GitHub release asset digest before installing or executing it, and aborts
if no checksum is available. Pin a version with
`sudo CLEANPANEL_VERSION=1.1.5 bash install.sh`.

See [docs/INSTALL.md](docs/INSTALL.md) for install options (with a domain, custom port) and manual installation.

After install, open the panel URL printed by the installer and choose the admin password on the setup page.

## Update

See [docs/UPDATE.md](docs/UPDATE.md) for the full update flow, and `update.sh` for a helper script.

Short version:

1. Check the [Releases](../../releases) page for the latest version.
2. Download the new binary.
3. Stop the panel service, back up the current binary, replace it, and start the service again.
4. Verify the version in the dashboard.

## Screenshots

![Overview dashboard](docs/screenshots/01-overview-desktop-dark.png)

![Inbounds](docs/screenshots/02-inbounds-desktop-dark.png)

![Exits](docs/screenshots/03-exits-desktop-dark.png)

![Users](docs/screenshots/04-users-desktop-dark.png)

![Overview on mobile](docs/screenshots/09-mobile-overview-dark.png)

![Subscription page on mobile](docs/screenshots/12-subscription-page-mobile.png)

More screenshots (settings, command palette, Cloudflare CDN editor, mobile inbounds, English UI) are in [docs/screenshots/](docs/screenshots/). All screenshots use demo data.

## Security

- Never share your admin credentials, API tokens or server addresses in public issues.
- Keep your server and the panel updated to the latest release.
- Use TLS (HTTPS) for the dashboard.
- See [SECURITY.md](SECURITY.md) for how to report a security issue.

## FAQ

**Do I need a domain?**
A domain is recommended so the dashboard can use TLS, but the panel can also run on an IP address.

**Which operating systems are supported?**
Ubuntu 22.04 and Ubuntu 24.04 are supported.

**Where do I get the latest version?**
From the [Releases](../../releases) page of this repository.

**How do I report a bug?**
Open an issue in this repository with the panel version, your operating system, and the steps to reproduce the problem. Do not include credentials, tokens or server addresses.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## License

CleanPanel is released under the MIT License. See [LICENSE](LICENSE).

## License and install statistics (v1.1.4)

CleanPanel activation is free and automatic: on first run the panel creates
a random install ID and obtains a free license from the official license
server — no key to request or enter. The panel contacts the license server
for activation and periodic checks. It sends only a random install ID, the
panel version, and aggregate lifetime
upload/download counters. It never sends users, configs, subscriptions, or
traffic content/destinations. The license server derives the server country
from the connecting IP for private install statistics and stores only an
HMAC hash of the IP. Responses are Ed25519-signed. A revoked license locks the
panel with the message “لایسنس قطع شد”. A signed active response grants seven
days of offline grace. Resale of the panel is prohibited; an abusive/reselling install can be revoked.

## IP scoring (v1.1.3)

The default `score_backend` is `alt`: ip-api is the first filter and
proxycheck.io is the final judge. Set `score_backend` to `ipin` to use the
original ipin.io checker when it is available. The alternative score is not
guaranteed to be identical to ipin; calibration showed it can be stricter for
some datacenter exits. An optional `proxycheck_key` raises that service's
daily quota and is stored only in panel settings.

## Building the binary (v1.1.5+)

The ipin.io scorer needs `curl_cffi` inside the PyInstaller build:

    pip install pyinstaller curl_cffi
    pyinstaller --onefile --collect-all curl_cffi panel.py

Without it the panel still runs, but ipin.io usually refuses the plain
request and scoring falls back to the alternative checker.
