# Changelog

## v1.1.5

- Real ipin.io scoring is back. ipin's Cloudflare front rejects datacenter
  IPs and non-browser TLS, so the panel now queries it with a Chrome TLS
  fingerprint (`curl_cffi`) through one of its own UP exits (home-ISP
  VPN Gate exits first) and replays the site's signed `__xq` / HMAC flow.
- New default `score_backend: auto`: ipin.io is the judge; the alternative
  checker (ip-api + proxycheck) is used only when ipin cannot answer, and
  such fallback verdicts are cached for 30 minutes so ipin is retried soon.
  `ipin` (ipin only) and `alt` (alt only) remain available.
- Build note: bundle `curl_cffi` in the binary
  (`pip install curl_cffi`, PyInstaller `--collect-all curl_cffi`).
  Without it the panel uses the legacy direct ipin request, then alt.

## v1.1.4

- Free automatic license activation: no per-buyer key. On first run the
  panel registers its random install ID with the license server; install
  statistics (server country, version, last online, aggregate
  upload/download) are recorded and an abusive install can be revoked
  (“لایسنس قطع شد”). A fresh or offline install is never stuck waiting.
- Sticky exits (Settings → Automation, default OFF): an exit that keeps a
  score up to `sticky_max_score` (1-3) stays in service instead of being
  swapped; new candidates above 0 are accepted up to that cap only when
  they are not datacenter IPs (residential preferred). `target_score`
  stays pinned at 0 and MooProxy exits are unchanged.

## v1.1.3

- Alternative IP scorer: ip-api first filter + proxycheck.io final judge, with
  `score_backend` switch between `alt` and `ipin`.
- Transparent per-buyer license activation, install statistics (server
  country, version, last online, aggregate upload/download), revocation and
  seven-day offline grace.
- Removed personal-domain defaults and built-in anonymous telemetry endpoint.
- Release tarball ships both flat install layout and nested self-update layout,
  with a SHA256 sidecar.

## v1.1.1

- Fixed bulk delete of Clean Pool exits: a deleted exit's config no
  longer returns to the reservoir, so deletions are permanent (as the
  confirmation dialog promises).
- The guard now deletes Clean Pool exits that stay down for over
  12 hours and refills the country from its ready reserve when one
  exists; countries without a reserve simply leave.
- New Aurora login page: animated aurora scene with a glass sign-in
  card.

## v1.1.0

- Subscription formats: the same subscription link can serve base64,
  Clash (`?format=clash`) and sing-box (`?format=singbox`) output.
- Generic upstream proxy import with immediate activation.
- Audited, safer self-updater.

## v1.0.39

- Events log page.
- Health page and health endpoint.
- Config preview without applying.
- Backup snapshot list with one-click restore.

## v1.0.38

- Removed the Psiphon, Proton and WireGuard sections (OpenVPN kept).
- Routing presets: ad-blocking, direct domestic sites, anti-leak DNS.
- Manually forced exits with score 1–3 are labelled as non-clean.
- Raw config editors moved behind an "advanced" toggle.

## v1.0.37

- Fixed a crash in the pool source tester; all seven registered pool
  sources can now be tested from inside the panel.

## v1.0.36

- Pool entries can carry externally measured score stamps; scores the
  panel measured itself are never overwritten by outside stamps.

## v1.0.35

- Clean Pool ships with a curated pack of public subscription sources, seeded on first run (fully editable and removable in the Clean Pool section).
- Added pool auto-hunt: the panel periodically tests registered sources for new configs and automatically adds verified score-0 configs to the pool (toggle and interval in the Clean Pool section; scans are light and incremental — already-tested configs are never retested).
- Fixed a latent crash in the pool source tester.

## v1.0.34

- Completed the country tables (242 ISO codes with Persian names and ipin country aliases); configs are no longer rejected because their country is missing from the tables.

## v1.0.33

- Added the Clean Pool («مخزن تمیز»): import verified-clean configs by country (txt file or paste), subscription sources the panel tests itself, and automatic replacement of dirty exits with a clean exit of the same country.

## v1.0.32

- Fixed the Psiphon HTTP proxy port collision: every tunnel used port 8080, so only the first location could start. Each location now gets its own HTTP proxy port.
- Psiphon exits with score 0–3 are now accepted and served (Psiphon only; other sources keep their existing score rules).
- Psiphon exits are now labeled with the «سایفون» prefix in the panel and in subscriptions.
- Fixed a leak: POST /api/psi/config no longer returns the full settings object (including the API token); it returns only Psiphon fields.
- Added TUIC inbound support, gated off on the bundled Xray 26.11.9 (which removed QUIC); it lights up automatically on an Xray build that still has QUIC.
- Added live traffic per user and inbound, online users, and daily/weekly usage charts.
- Added a routing-rules editor and DNS settings.
- General stability improvements.

## v1.0.31

- Added a Psiphon + Proton VPN section: Psiphon tunnel locations (via partner config) and Proton WireGuard exits.
- Fixed partner-config validation to accept the list form of the server list.
- Fixed the updater to look for the versioned release asset name first.
- General stability improvements.

## v1.0.30

- Added XHTTP/TLS inbound support.
- General stability improvements.

## v1.0.29

- Added Cloudflare WebSocket inbound support.

## v1.0.25

- Added creating an inbound from a link.

## v1.0.23

- Full UI redesign.
- Added announcements.
- Added traffic settings.

## Earlier

- Earlier versions are available in the release history of this repository.
