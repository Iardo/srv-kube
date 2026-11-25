# ComfyUI

Node-based UI for Stable Diffusion image/video generation workflows.

## Security

ComfyUI has no login of its own. Optionally put it behind Tinyauth instead, set `COMFYUI_TINYAUTH` in this host's `.env` (Override
section) to `true`, e.g. `COMFYUI_TINYAUTH=true`,
then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.

## Models from Civitai

A model whose URL is on `civitai.com` needs an API key, the ones from Hugging Face do not.
Set `COMFYUI_CIVITAI_API_KEY` in the host's `.env-secrets.local`, or as an environment variable, then run `models.py`.
The key is sent only to `civitai.com`, and without it those models are skipped.
