# macOS

- Docker on macOS runs inside a Linux virtual machine, like Colima, so the host is not the machine the containers see
  - Every image needs an `arm64` build on Apple Silicon, one that only has `amd64` fails the whole `pull` with `no matching manifest for linux/arm64/v8`, the other images then show as `Interrupted`
  - A `devices:` mapping of a host disk, like the `/dev/sda` of `serv/beszel`, does not exist inside the virtual machine, a host `komodo-override.yml` clears it with `devices: !reset []`
  - The Docker socket is not `/var/run/docker.sock`, Periphery needs `DOCKER_HOST` pointing to the virtual machine's socket, otherwise a good Deploy still shows the Stack as `DOWN`
- A host that needs a change no other host needs keeps it in `host/<host>/komodo-override.yml`, never in `serv/<name>`
  - Add it to `file_paths` in that host's `komodo-stk.toml`, after `komodo-dpl.yml`, Komodo merges the files in that order
  - `init.py` and `cleanup.py` only read and write `docker-compose.yml` and `komodo-dpl.yml`, so the override is never touched
- A script under `utils/task/` or a service's `task/` runs on the host, so it must work with macOS's bash 3.2 and BSD tools
  - `declare -A` needs bash 4 or newer, the host installs one with `brew install bash`, and `/opt/homebrew/bin` must come first in Periphery's `PATH`
  - Prefer a form that works on both, like `(sha256sum 2>/dev/null || shasum -a 256)`, over a GNU-only option such as `sed -i` without a suffix or `readlink -f`
- Periphery runs as a LaunchDaemon with `UserName` set to the owner of Docker, never as root, see `local-komodo` for its variables
- The stack's `clone_path` and `run_directory` cannot be `/etc/srv-kube`, `/etc` belongs to root and Periphery does not run as root, use a folder in the user's home
