# WireGuard Easy

WireGuard VPN server (`wg-easy`) with a web UI for managing clients.

## Login

The web UI password is set via `PASSWORD_HASH`, already handled with a
dummy value and generation instructions in `source/serv.py`'s envs_list,
see that file for how to generate a real one.

## Ports

- `WIREGUARD_EASY_VPN` (default `51820/udp`): the actual WireGuard tunnel.
- `WIREGUARD_EASY_WEB_HTTP` (default `51821`): the management web UI.

## Remote access to your home LAN

Use this to reach your whole home network from outside, not just the
machine this service runs on. Deploy it on a machine that stays on inside
that network, e.g. `iardo-home-nas`, not on the device that travels.

1. Check whether your ISP gives this network a public IP, or uses CGNAT.
   With CGNAT, port forwarding never works, no matter how it's configured,
   a different approach is needed, e.g. a VPN server on a VPS instead.
2. On the home router, forward the `WIREGUARD_EASY_VPN` UDP port (default
   `51820`) to this service's host, on its local IP.
3. If the public IP isn't fixed, register a dynamic DNS hostname instead
   (DuckDNS, No-IP, Cloudflare with an update script), pointing at this
   network's current public IP.
4. Set `WG_HOST` to that public IP or hostname, see below.
5. Create a peer from the web UI, and set its `AllowedIPs` to the home
   network's full subnet, e.g. `192.168.1.0/24`, not only the tunnel's own
   IP. Otherwise only this service's own host becomes reachable, not the
   rest of the devices on that network.
6. On the host machine itself, not inside the container, enable IP
   forwarding and a NAT/masquerade rule towards its LAN interface, so
   traffic from a peer can reach other devices on that network.

## Required: set `WG_HOST`

`WG_HOST=localhost` in `.env` is a placeholder, it must be overridden in
this host's own `.env` (Override section, same pattern as `CADDY_DOMAIN`
and other per-host overrides) to the real public IP or domain clients
will connect to, e.g. `WG_HOST=vpn.iardo.dev`. Left as `localhost`, every
generated client config points at `localhost` and none of them can reach
the server.
