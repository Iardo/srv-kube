# ComfyUI

- `serv/comfyui/install.sh` needs `git`, `python3`, `pip`, and `venv`; same fail-fast-with-instructions behavior as llama.cpp's script if any are missing, never an unattended `sudo apt-get`
- Builds a `.venv` under `code/.venv` and installs `code/requirements.txt` into it, then writes a `comfyui` wrapper script to `~/.local/bin` that execs `code/main.py` through that venv's Python
- Unlike llama.cpp, ComfyUI's own repo ships multiple model subfolders (`code/models/<category>/`, e.g. checkpoints, loras, vae); the install script moves each one's contents out to `$HOME/llms/models/comfyui/<category>` and symlinks it back in place, category by category, rather than symlinking a single top-level `models` folder
- The model list at `host/<host>/data/comfyui/models.yml` and `models.py` work exactly like llama.cpp's, just under `serv/comfyui/data/`
- Start it by hand once installed: `comfyui --listen 0.0.0.0`
- The containerized path (`serv/comfyui/docker-compose.yml`) runs `ghcr.io/ai-dock/comfyui:latest-cuda`, and mounts two volumes instead of one: `./data/models:/opt/ComfyUI/models` and `./data/output:/opt/ComfyUI/output`, the generated-image output folder has no equivalent in the native install, where it just lands under `code/output` inside the ComfyUI checkout itself
  - `COMFYUI_WEB_HTTP` is the published port, same auto-generated-by-`init.py` rule as `LLAMA_CPP_WEB_HTTP`
