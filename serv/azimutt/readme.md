# Azimutt

Azimutt's own registration has no "disable signup" toggle, and no concept
of a separate admin account, whoever registers is just a normal user that
owns their own organizations/projects.

## Locking it down

On a host exposed to the internet, wrap the whole site in `tinyauth`
instead (see `serv/caddy/readme.md` for the mechanism), set
`AZIMUTT_TINYAUTH` in that host's `.env` (Override section), e.g. `AZIMUTT_TINYAUTH=true`. This is the one exception to that
mechanism's usual rule (meant for services with no login of their own):
here the point isn't to replace Azimutt's login, it's to stop anyone
unauthenticated from even reaching the register/login page at all.

The login that matters day to day is still Azimutt's own, register your
own account there first, that's your "admin" account, there's no other
kind.

As defense in depth on top of the Caddy wall, `REQUIRE_EMAIL_ENDS_WITH`
(set in `serv/azimutt/.env`) can also restrict which email domains are
allowed to register, and `GLOBAL_ORGANIZATION_ALONE` + `GLOBAL_ORGANIZATION`
force every new account into one single organization instead of letting
each user create their own.

## Gateway

The browser calls the gateway directly to query external databases, so it needs a public address.
The gateway has no login and is not published to the host, Caddy reaches it over the `caddy` network.

- Set `AZIMUTT_GATEWAY_URL` to the address the browser uses, and `AZIMUTT_GATEWAY_ORIGIN` to the address of Azimutt itself, in the host's `.env`.
- Add a route for it to the host's `caddyfile`, above the `# Services` line, behind Tinyauth.
  - The CORS preflight request, `OPTIONS`, must skip the login, because the browser sends it with no cookie.
- Queries start from the host, so the external databases must allow its IP.
