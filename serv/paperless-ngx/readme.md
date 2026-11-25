# Paperless-ngx

Document management / OCR archive. Has a real login (Django session auth),
this repo doesn't disable or bypass it, `PAPERLESS_ENABLE_HTTP_REMOTE_USER`
and `PAPERLESS_AUTO_LOGIN_USERNAME` (both insecure shortcuts upstream warns
against on a public instance) are left unset.

## First-run setup

No admin account is auto-created, `PAPERLESS_ADMIN_USER`/
`PAPERLESS_ADMIN_PASSWORD` aren't set. The login screen shows up right away
but no credentials exist for anyone yet, deploy this without a public domain
first, create the first superuser from the host, then expose it:

```
docker exec -it paperless-ngx-web python manage.py createsuperuser
```
