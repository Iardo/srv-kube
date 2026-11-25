# Pangolin

Self-hosted reverse proxy and tunnel manager, with its own login.
It exposes apps that sit behind a firewall or NAT, through a small agent called Newt that runs next to each app.

## Requirements

- A dedicated host, because it takes the ports `80`, `443`, `51820/udp` and `21820/udp`.
  - It cannot share a host with Caddy or any other service that listens on `80` or `443`.
- Two DNS records pointing at that host.
  - `PANGOLIN_DASHBOARD_DOMAIN`, for the dashboard, like `pangolin.example.com`.
  - A wildcard for `PANGOLIN_BASE_DOMAIN`, like `*.example.com`, for the apps it publishes.

## Setup

- Fill in `PANGOLIN_BASE_DOMAIN`, `PANGOLIN_DASHBOARD_DOMAIN` and `PANGOLIN_LETSENCRYPT_EMAIL` in the host's `.env-secrets`.
  - `PANGOLIN_SERVER_SECRET` is generated, do not change it later.
- Deploy, `task/task-set-initial-files.sh` writes the three config files from the examples in `conf/`.
- Open `https://<PANGOLIN_DASHBOARD_DOMAIN>/auth/initial-setup` to create the first admin.

## Notes

- Config files are generated once and never overwritten, delete one to have it generated again.
- The backup covers `/app/config`, which holds the database and Gerbil's WireGuard key.
  - Certificates are in `data/letsencrypt`, they are reissued on their own if lost.
