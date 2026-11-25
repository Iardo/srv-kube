# Wolf

Streams games and full desktops to Moonlight clients from a GPU machine.
Several people can play at the same time, each session is its own container.

## Host requirements

A compose file cannot do these, do them once on the machine:

- A GPU, Intel or AMD works as shipped, NVIDIA needs the extra steps below.
- `/dev/uinput` must exist.
- Install Wolf's udev rules, then reload them and redeploy:
  ```
  sudo curl -o /etc/udev/rules.d/85-wolf.rules https://raw.githubusercontent.com/games-on-whales/wolf/stable/85-wolf.rules
  sudo udevadm control --reload-rules && sudo udevadm trigger
  ```
- Several GPUs: set `WOLF_RENDER_NODE` in this host's `.env` to the right `/dev/dri/renderD*`.

## NVIDIA

Driver 530.30.02 or newer and `nvidia-drm.modeset=1` on the kernel command line.
The simple way, which upstream marks as less stable, is the NVIDIA Container Toolkit,
add this to the `wolf` service:
```yaml
    environment:
      NVIDIA_DRIVER_CAPABILITIES: all
      NVIDIA_VISIBLE_DEVICES: all
    deploy:
      resources:
        reservations:
          devices:
            - driver: nvidia
              count: all
              capabilities: [gpu]
```
The stable way builds a driver volume by hand, see upstream's quickstart.

## Pair a client

Open Moonlight on the client, add this host's address, then enter the PIN at
`http://<host>:47989/pin/`, the link is in `docker logs wolf`.

## Why it does not fit Komodo perfectly

Wolf creates the session containers itself through the Docker socket,
so Komodo and `docker compose` never see them. What that means in practice:

- A stack deploy or stop only touches `wolf`, running sessions are not recreated.
- The session containers are not in the stack's list in Komodo.
- The apps Wolf offers come from `/etc/wolf/cfg/config.toml`, they use floating image tags
  (`:edge`), that is upstream's design and is outside this repo.
- The ports are fixed (47984, 47989, 47999, 48010, 48100, 48200), they cannot go through Caddy.

## Notes

- It holds the Docker socket, anyone who controls it controls the host.
- Use it or Sunshine, not both, they share the same ports.
