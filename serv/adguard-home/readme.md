# AdGuard Home

DNS sinkhole / ad-blocker.

## Security: complete the setup wizard before going public

The first-run setup wizard (on `ADGUARD_HOME_WEB_HTTP`, mapped to the
container's `:3000`) is where the admin account gets created, there's
no env var to pre-seed it. Whoever reaches it first sets that account,
same class of race as this repo's other first-run-claims-admin
services.

AdGuard Home itself stops serving the wizard on that port once setup
completes (it switches to the configured panel port, `ADGUARD_HOME_PANEL`),
but the Docker port mapping stays published regardless, so finish the
wizard before exposing it:
```
ssh -L 5017:127.0.0.1:<ADGUARD_HOME_WEB_HTTP> <host>
```
Then open `http://localhost:5017` and complete setup there.
