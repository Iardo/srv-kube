# excalidraw

Collaborative whiteboard/sketching tool.

## Security

excalidraw has no login of its own configured here. Optionally put it
behind Tinyauth instead, set `EXCALIDRAW_TINYAUTH` in
this host's `.env` (Override section) to `true`, e.g. `EXCALIDRAW_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
