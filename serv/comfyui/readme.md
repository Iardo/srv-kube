# ComfyUI

Node-based UI for Stable Diffusion image/video generation workflows.

## Security

ComfyUI has no login of its own. Optionally put it behind Tinyauth instead, set `COMFYUI_TINYAUTH` in this host's `.env` (Override
section) to `true`, e.g. `COMFYUI_TINYAUTH=true`,
then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
