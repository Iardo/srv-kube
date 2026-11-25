# ComfyUI

Node-based UI for Stable Diffusion image/video generation workflows.

## Security

ComfyUI has no login of its own. Optionally put it behind Caddy's own basic
auth instead, set `COMFYUI_CADDY_AUTH_USER` in this host's `.env` (Override
section) to a username of your choice, e.g. `COMFYUI_CADDY_AUTH_USER=admin`,
then redeploy.

The password ends up generated in `.env-secrets.local` as
`COMFYUI_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
