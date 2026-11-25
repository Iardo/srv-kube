# Umami

## Security: change the default admin password immediately after first login

On first boot (empty database), Umami creates a default admin user:

```
username: admin
password: umami
```

Umami has no env var to seed a different value, upstream closed that
request as not planned.
Since v3.5.0, it forces a password change right after this login, so the
exposure window is only until you log in once.
Log in with the credentials above, then change the password when prompted,
or later from `Settings > Users`.
