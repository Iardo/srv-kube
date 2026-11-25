# Forgejo

Self-hosted git server (Gitea-compatible).

`FORGEJO_SECRET_KEY` being set makes Forgejo skip the web install wizard
on first boot (`INSTALL_LOCK` is set automatically), but no admin user
exists yet, there is no sign-up form left to create one from.

Set `FORGEJO_DOMAIN` in this host's `.env` (Override section) to match
Caddy's own auto-generated route for `serv/forgejo`, always
`forgejo.<CADDY_DOMAIN>`, e.g. `forgejo.example.com`, not a freely chosen
name, Caddy has no way to serve a different one. It's used for Forgejo's
own `ROOT_URL`, wrong clone/webhook URLs otherwise.

## First-run setup

No admin account is created automatically, so the web UI has no one to
log in as and no open sign-up form to create one from. Create it by
hand instead, on the host, once the stack is up:

```
docker exec -u 1000 -it forgejo-web forgejo admin user create --admin --username <user> --password <password> --email <email>
```

`-u 1000` matters, `docker exec` defaults to root even though the main
process already runs as `USER_UID`/`USER_GID` (`1000`), and Forgejo
refuses to run as root.

Replace `<user>`, `<password>`, and `<email>` with the real admin
account, then log in with those credentials at this host's
`FORGEJO_DOMAIN`.
