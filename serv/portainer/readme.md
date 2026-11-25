# Portainer

Docker management web UI (CE, `alpine-sts` channel).

## First-run setup

Portainer CE gives a 5 minute window after `portainer-web` first starts to
set the admin password through the web UI
(`https://<host>:${PORTAINER_WEB_HTTPS:-9443}`). Miss it and the instance
shows "Your Portainer instance timed out for security purposes" and refuses
new admin creation.

If that happens, restart the container to get a fresh window:

```
docker restart portainer-web
```

Then reopen the web UI and set the admin password right away.
