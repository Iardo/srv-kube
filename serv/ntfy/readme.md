# ntfy

Push notification service, publish and subscribe to topics over plain HTTP.

## Security

Nobody can read or publish without logging in, `NTFY_AUTH_DEFAULT_ACCESS` is `deny-all`.
The users live in `data/lib/user.db`.

Create the admin once, after deploying, it asks for the password.

```
docker exec -it ntfy-web ntfy user add --role=admin admin
```

Create a token for scripts, so they do not need the password.

```
docker exec ntfy-web ntfy token add admin
```

Send it as `Authorization: Bearer <token>` on every request.
The apps and the web page ask for the username and password in their settings.

Do not also set `NTFY_TINYAUTH`, the apps cannot answer Tinyauth's login page on top of ntfy's.

## Topics

A topic is created the first time someone publishes or subscribes to it, there is no command for it.
Names only take letters, numbers, `-` and `_`, a `/` is not allowed, so `my-topic` and not `my/topic`.

## Users

Run these from the host's folder.

```
docker exec -it ntfy-web ntfy user add --role=admin admin
docker exec -it ntfy-web ntfy user add <user>
docker exec ntfy-web ntfy access <user> <topic> read-only
docker exec ntfy-web ntfy user list
```
