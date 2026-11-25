# Stalwart

Mail server with a built-in web admin UI (SMTP+IMAP+JMAP).
Outbound-only here, same posture as `serv/maddy`: no port 25 published,
just relaying other services' mail out.
See `serv/maddy/readme.md` for the lighter, no-UI option this repo also has.

## Before first deploy

- DNS prerequisites, outside this repo:
  a static public IP and the server's hostname resolving to it.
- `CADDY_DOMAIN` (this host's mail domain, e.g. `example.com`,
  so mail addresses are `user@example.com`) and `STALWART_DOMAIN` (this server's own hostname,
  e.g. `stalwart.example.com`) must both already be set in this host's `.env`,
  under Override, the first bootstrap needs both.

## First-run setup

Fully automatic, no wizard: `serv/stalwart/task/task-bootstrap.sh`
(wired into this host's `komodo-stk.toml` `pre_deploy.command`) skips
Stalwart's interactive setup entirely on a brand new deploy.

How: Stalwart enters "bootstrap mode" (wizard only, no mail services)
whenever its `config.json` is missing.
The task writes a minimal one itself, starts the image once in "recovery mode"
(plain HTTP admin API, no mail services either, but no wizard) against the same volumes
the real container uses, applies a domain/hostname plan through
[`stalwart-cli`](https://github.com/stalwartlabs/cli), then exits.
The real `stalwart` service, started right after by `docker compose up`,
finds `config.json` already there and starts straight into normal mode, already configured.
It's idempotent: a host that's already bootstrapped skips all of this on every later deploy.

`STALWART_RECOVERY_ADMIN` is set from a generated password
(`STALWART_RECOVERY_ADMIN_PASSWORD` in this host's `.env-secrets.local`) instead of the random,
once-printed one Stalwart otherwise generates, so the admin login (`admin` / that password)
is known upfront.
It's accepted in every mode, not just recovery mode,
so it works as a permanent login, not a one-off,
used by the bootstrap task and by you to sign in afterwards.

What's still manual, this repo can't do it for you:

1. Publish the SPF/DKIM/DMARC records for `CADDY_DOMAIN` at your DNS provider.
   Get the exact values by signing in at `https://<STALWART_DOMAIN>/admin` with `admin` and
   `STALWART_RECOVERY_ADMIN_PASSWORD` (account management,
   or the DKIM key Stalwart generated automatically during bootstrap).
2. Create a submission login from the same WebUI (account management),
   used by other services in this repo to authenticate when sending mail through `stalwart:465`.

Rotating the admin password: change `STALWART_RECOVERY_ADMIN_PASSWORD` in `.env-secrets.local`
and redeploy, no restart dance needed, it's read on every start.

If the bootstrap task ever fails partway (logs it to stderr and exits non-zero),
it also deletes the `config.json` it wrote,
so the next deploy retries cleanly instead of getting stuck thinking it already finished.
