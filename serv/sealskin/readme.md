# SealSkin

Runs desktop apps (Blender, browsers and more) in isolated containers on this server
and streams them to any browser or phone. A browser extension can also open links and
files from the web in a session instead of on your own machine.

## First login

Open `https://<host>:<SEALSKIN_WEB_HTTPS>` and sign in with the root key,
the server writes it on the first start:
```
cat serv/sealskin/data/config/root_key
```
Copy it, then delete the file. The same folder has `admin.json` to import into the extension or app.

## Requirements

- The web app needs a **trusted certificate**, the self-signed one only serves the extension and apps.
  Set `SEALSKIN_DOMAIN` in this host's `.env` and put your certificate at `data/config/ssl/proxy_cert.pem`
  and `proxy_key.pem`, or go through Caddy.
- `PUID` and `PGID` own `data/config` and `data/storage`, and every session container.
- If a launch fails with a permission error on the Docker socket:
  ```
  sudo chmod g+rw /var/run/docker.sock
  ```
- NVIDIA sessions need driver 580 or newer with `nvidia-drm.modeset=1`, and Container Toolkit 1.20.1 or newer.
  Without a GPU the apps run on the CPU.

## Behind Caddy

This repo's Caddy forwards to the HTTPS port as is. Session isolation, which opens every session
on its own subdomain, needs a wildcard certificate and extra settings, see upstream's
"Behind a reverse proxy" page (`SEALSKIN_PUBLIC_URL`, `SEALSKIN_TRUSTED_PROXIES`).

## Notes

- It holds the Docker socket, anyone who controls it controls the host.
- Each running app takes roughly 1 to 2 GB of RAM, more for heavy ones like Blender.
- The apps come from LinuxServer.io images, installed from the web app's catalog.

## Backup

`task/data-backup.sh` only archives `data/config`, the users, keys and certificates.
It does not back up `data/storage`, the files users keep inside their sessions, they are lost with the host.
Session containers are not backed up either, the server recreates them.
