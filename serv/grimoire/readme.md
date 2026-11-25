# Grimoire: No Login

Grimoire (1.x, the single-container architecture this repo pins) has no
account/login system of its own. Upstream describes it as local-first and
loopback-first, and explicitly says exposing it on the public internet isn't
a supported mode, a tunnel/VPN/reverse-proxy-with-auth is meant to sit in
front of it instead.

Anyone who reaches this service's URL gets full access to every bookmark
stored in it. Keep it off the public internet, don't give it a Caddy domain,
reach it over a VPN or an SSH tunnel instead.
