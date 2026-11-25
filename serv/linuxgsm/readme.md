# LinuxGSM

Dedicated game servers from a command line tool, one container per game.
Covers games Pterodactyl does not, the full list is `serverlist.csv` in the LinuxGSM repo,
its `shortname` column is the image tag.

## How it works

The container installs the game on first start, then keeps it updated every `UPDATE_CHECK` minutes.
Everything lives in the `/data` volume, one volume per game.

Commands run inside the container as `linuxgsm`, the script is named after the game:
```
docker exec -it --user linuxgsm linuxgsm-mc ./mcserver details
docker exec -it --user linuxgsm linuxgsm-mc ./mcserver console
```

## Another game

1. Copy the `linuxgsm-mc` service and its volume, rename both after the game, e.g. `linuxgsm-cs2`.
2. Take the image tag from the `shortname` column, e.g. `cs2`, and pin its digest:
   ```
   docker buildx imagetools inspect ghcr.io/gameservermanagers/gameserver:cs2
   ```
   Use `ghcr.io/gameservermanagers/gameserver@sha256:<digest> # cs2`.
3. Deploy, read the container's log for the ports, then open them in the firewall.

## Notes

- Uses the host network, two games with the same port cannot run at once.
- There is no web UI, use Pterodactyl for that.
- Minecraft here is Paper, the first start downloads it and may need the EULA accepted in `/data/serverfiles/eula.txt`.
