# Mailpit

SMTP test server, catches outgoing mail from other services instead of sending it.

## Login

The web UI writes its own auth file from the generated password on every start,
Mailpit has no hashing CLI of its own, plaintext is a supported password-file format.

Username: `admin`.
Password: `MAILPIT_UI_PASSWORD`, in this host's `.env-secrets.local`.
