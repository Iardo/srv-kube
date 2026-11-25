# moodist

Ambient background noise/soundscape player.

## Security

moodist has no login of its own configured here. Optionally put it
behind Caddy's own basic auth instead, set `MOODIST_CADDY_AUTH_USER` in
this host's `.env` (Override section) to a username of your choice, e.g.
`MOODIST_CADDY_AUTH_USER=admin`, then redeploy.

The password ends up generated in `.env-secrets.local` as
`MOODIST_CADDY_AUTH_PASSWORD`. See `serv/caddy/readme.md` for how this
mechanism works.
