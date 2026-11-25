# moodist

Ambient background noise/soundscape player.

## Security

moodist has no login of its own configured here. Optionally put it
behind Tinyauth instead, set `MOODIST_TINYAUTH` in
this host's `.env` (Override section) to `true`, e.g. `MOODIST_TINYAUTH=true`, then redeploy.

The login is Tinyauth's one shared account, see `serv/caddy/readme.md`.
