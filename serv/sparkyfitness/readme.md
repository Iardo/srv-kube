# SparkyFitness

Self-hosted nutrition/fitness tracker.

## First-run setup

No seeded admin account, the first user to register through the normal
sign-up screen is automatically promoted to admin.

1. Open `https://${SPARKYFITNESS_DOMAIN}` (or the SSH-tunneled
   `SPARKYFITNESS_WEB_HTTP` port) and register that first account.
2. Once it exists, set `SPARKYFITNESS_DISABLE_SIGNUP=true` in the host's
   `.env` (Override section) and redeploy, so the app stops accepting
   further public sign-ups.

To set `SPARKY_FITNESS_ADMIN_EMAIL` instead (grants admin to that email on
startup rather than relying on registration order), fill in
`SPARKYFITNESS_ADMIN_EMAIL` in the host's `.env-secrets`.
