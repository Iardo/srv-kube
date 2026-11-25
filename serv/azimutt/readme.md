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
