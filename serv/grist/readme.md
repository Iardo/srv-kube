# Grist

Spreadsheet/database hybrid.

## Security: no built-in username/password login

Grist Core has no native login wall at all, confirmed against its own docs and
community reports. `GRIST_SESSION_SECRET` only signs session cookies, it doesn't
gate access. Setting `GRIST_FORCE_LOGIN=true` by itself does nothing useful either,
with no sign-in method configured it either shows a dead login page or, if
`GRIST_DEFAULT_EMAIL` is also set, silently logs anyone back in as that identity,
no credential ever checked. That's why this repo doesn't set either of those flags,
doing so would look like a fix without being one.

Grist's own real options for a self-hosted instance:
- OIDC or SAML, needs a paid Enterprise activation key.
- Sign in with getgrist.com, ties identity to their hosted cloud service.
- Forward auth (`GRIST_FORWARD_AUTH_HEADER`), Grist trusts a header set by
  whatever sits in front of it, so the actual login wall has to live there instead,
  e.g. `serv/authentik` (already in this repo) configured as a forward-auth proxy,
  or Caddy with a `basicauth` directive in front of this domain.

Until one of those is set up, treat this instance as fully open to anyone
with the URL, same as leaving it with no reverse proxy at all.
