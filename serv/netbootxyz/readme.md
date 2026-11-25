# netbootxyz

PXE network boot menu, web UI for managing boot entries plus the asset
server and TFTP server PXE clients actually boot from.

## Assets

Files for local boots, like ISOs, kernels and live images, live in `data/assets`.
Nginx serves that folder on the assets port, `NETBOOTXYZ_ASSETS_HTTP`.
The web UI has a local assets menu that downloads them from GitHub into that folder.
Booting from the local copy is much faster than downloading on every boot.
For the menu to use them, set `live_endpoint` in `boot.cfg` to this server's assets address, with the port.
Edit `boot.cfg` in the web UI, or in `conf/menus/boot.cfg`.

## Custom menu

The menus live in `conf/menus`, edit them in the web UI or directly there.
Local overrides go in `conf/menus/local-vars.ipxe`.
Upstream loads an optional `custom/custom.ipxe` as a user menu, what it needs enabled depends on the image version.
Check it in the web UI before relying on it, the netboot.xyz documentation is the reference.

## DHCP

The container has no DHCP server, the network's own DHCP must point clients to it.
Set `next-server` to this server's IP and the boot file name by client type.

| Client                  | Boot file                   |
| ----------------------- | --------------------------- |
| BIOS                    | `netboot.xyz.kpxe`          |
| UEFI x86_64             | `netboot.xyz.efi`           |
| UEFI x86_64 Secure Boot | `secureboot-x86_64/shimx64.efi` |
| UEFI ARM64              | `netboot.xyz-arm64.efi`     |

If a NIC does not work with these, use the `-snp` or `-undionly` variants, the full list is in the image's readme.
TFTP is UDP on `NETBOOTXYZ_TFTP`, PXE clients only use the standard port, `69`.

## Security

netbootxyz's web UI has no login of its own configured here.
Optionally put it behind Tinyauth instead, set
`NETBOOTXYZ_TINYAUTH` in this host's `.env` (Override section) to
`true`, e.g. `NETBOOTXYZ_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
