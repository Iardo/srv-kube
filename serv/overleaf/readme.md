# Overleaf

Self-hosted collaborative LaTeX editor (Community Edition, 6.3.4).

## First-run setup

Community Edition has no public sign-up form, no account exists after the
stack comes up. Create the first (admin) user by hand, once the stack is
up:

```
docker exec overleaf-web /bin/bash -ce "cd /overleaf/services/web && node modules/server-ce-scripts/scripts/create-user --admin --email=<email>"
```

Replace `<email>` with the real admin address. The command does not set a
password itself, it prints a one-time URL in its output, open it to set
the password and log in for the first time.
