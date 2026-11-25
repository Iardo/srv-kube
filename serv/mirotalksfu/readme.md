# MiroTalk SFU

Self-hosted video conferencing (WebRTC).

## Security

MiroTalk's own `HOST_PROTECTED`/`HOST_USER_AUTH` flags only gate who can
*create* a room, once a room exists anyone can join it without logging in
(confirmed against upstream's `isAllowedRoomAccess` logic, a `roomExist`
fallback allows anonymous joins regardless of those flags). They're not set
here for that reason, they wouldn't actually close the gap.

Caddy's own `basic_auth` is used instead, it gates the whole route before
any request reaches the app, see `serv/caddy/readme.md` for the mechanism.
Set `MIROTALKSFU_CADDY_AUTH_USER` in this host's `.env` (Override section)
to turn it on.

`API_KEY_SECRET` (the REST API's own auth) ships with an insecure published
default upstream, this repo overrides it with a generated secret,
`MIROTALKSFU_API_KEY_SECRET`.
