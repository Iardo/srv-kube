# Woodpecker

CI engine (code-first pipelines, runs them as Docker containers via its
agent, with a shared `dagger` engine for pipeline steps that use the
`dagger` CLI).

## Security: forge, via Forgejo (self-hosted, not GitHub)

Woodpecker has no login of its own, it authenticates through whichever
"forge" (git host) is configured, since it needs that forge's API to list
your repos and register webhooks anyway. This repo configures it against
`serv/forgejo` (self-hosted, Gitea-compatible), needs that deployed on the
same host first.

### Forgejo: OAuth application

1. Log into Forgejo as its admin user (see `serv/forgejo/readme.md`'s
   first-run setup if that account doesn't exist yet).
2. **Site Administration → Applications → Manage OAuth2 Applications
   → Create**.
   - Name: `woodpecker`, or anything that identifies it.
   - Redirect URI: `https://<this host's WOODPECKER_DOMAIN>/authorize`,
     exactly that path, Woodpecker doesn't accept anything else.
3. Copy the generated **Client ID** and **Client Secret**, both shown once.

### This host's secrets

Fill in this host's `.env-secrets.local`:
```
WOODPECKER_GITEA_CLIENT=<client id from step 3>
WOODPECKER_GITEA_SECRET=<client secret from step 3>
WOODPECKER_ADMIN=<your Forgejo username>
```
For example, if your Forgejo username is `<user>`:
```
WOODPECKER_ADMIN=<user>
```
`WOODPECKER_ADMIN` closes registration entirely, only that Forgejo account
can log in, and it becomes Woodpecker's admin. No one else can register,
there's no open sign-up here.

Then redeploy both Forgejo and Woodpecker.
Log into Woodpecker through its own UI first, with that same Forgejo
account, it redirects to Forgejo to authenticate, same as any OAuth login.

## Notes

- `FORGEJO_SSH` (Forgejo's own SSH port, for `git clone`/`git push` over
  SSH) isn't routed through Caddy, it's a raw TCP port, open it directly in
  this host's firewall if you want to clone over SSH instead of HTTPS.
- `woodpecker-agent` mounts `/var/run/docker.sock`, anyone who can push a
  pipeline here can run arbitrary containers on this host. Keep
  `WOODPECKER_ADMIN` to accounts you trust, don't add Forgejo users you
  don't fully trust with this host.
