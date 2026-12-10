# Supported countries

Which countries each part of CleanPanel supports. Country lists are the
defaults in v1.1.1; they can change in later versions.

## Exits — MooProxy

MooProxy offers 137 countries. The panel hunts these five by default:
Germany (DE), France (FR), United Kingdom (GB), Netherlands (NL),
United States (US) — any other MooProxy country can be added to the
hunt list in Settings.

See [docs/MOOPROXY.md](MOOPROXY.md) for how to set up MooProxy.

## Exits — VPN Gate

Australia (AU), United Kingdom (GB), Hong Kong (HK), Hungary (HU),
Italy (IT), Japan (JP), South Korea (KR), Thailand (TH),
Turkey (TR), Ukraine (UA).

## Telegram proxy

The Telegram proxy runs on the panel server itself, so its location is the
server's location. There is no country selection for it.

## Exits — Clean Pool

The Clean Pool holds verified-clean configs for any country (242 ISO
country codes with Persian and English names). One exit per country is
active at a time; the rest stay as ready reserves and replace the
active exit automatically if it goes dirty or stays down.

## OpenVPN

OpenVPN is a server-level inbound: its location is the panel server's
location. There is no country selection for it.

## Cloudflare inbounds (WebSocket / XHTTP-TLS)

A Cloudflare inbound uses the country of the exit it is bound to — the
Cloudflare path only changes how the connection reaches the server, not
which exit country it uses.
