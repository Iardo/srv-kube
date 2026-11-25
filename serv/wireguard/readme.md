# WireGuard

WireGuard VPN server, plain config files, no web UI.

## Adding or removing peers

Client configs are static files generated at startup, there's no UI to
manage them.

1. Set `PEERS` in `docker-compose.yml` to the number of client configs
   you want. Each one gets its own folder under `./conf`, e.g. `peer1`,
   with a `.conf` file and a QR code `.png` for that device's WireGuard
   client.
2. To add more peers later, raise `PEERS` and redeploy. Only the new
   peer folders get created, existing ones are left untouched.
3. To remove a peer, delete its `Peer` block from
   `./conf/wg_confs/wg0.conf` (match it by its public key), then delete
   its `./conf/peerN` folder, then restart the container so the running
   WireGuard interface picks up the change.

## Differences from `wireguard-easy`

- No web UI, no password-protected panel surface to secure.
- No `WG_HOST` variable, each peer's address goes directly into its
  generated `.conf` file instead, see below.
- Peers are managed by editing files directly, not through a browser,
  see "Adding or removing peers" above.

## Remote access to your home LAN

Use this to reach your whole home network from outside, not just the
machine this service runs on. Deploy it on a machine that stays on inside
that network, e.g. `iardo-home-nas`, not on the device that travels.

1. Check whether your ISP gives this network a public IP, or uses CGNAT.
   With CGNAT, port forwarding never works, no matter how it's configured,
   a different approach is needed, e.g. a VPN server on a VPS instead.
2. On the home router, forward the `WIREGUARD_VPN` UDP port (default
   `51820`) to this service's host, on its local IP.
3. If the public IP isn't fixed, register a dynamic DNS hostname instead
   (DuckDNS, No-IP, Cloudflare with an update script), pointing at this
   network's current public IP.
4. In each generated peer's `.conf` file, set its `Endpoint` to that
   public IP or hostname, followed by `:` and the `WIREGUARD_VPN` port.
5. In that same file, set `AllowedIPs` to the home network's full subnet,
   e.g. `192.168.1.0/24`, not only the tunnel's own IP. Otherwise only
   this service's own host becomes reachable, not the rest of the devices
   on that network.
6. On the host machine itself, not inside the container, enable IP
   forwarding and a NAT/masquerade rule towards its LAN interface, so
   traffic from a peer can reach other devices on that network.
