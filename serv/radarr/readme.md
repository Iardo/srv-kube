# Radarr

Movie collection manager.

## Security: enable authentication immediately after first login

`RADARR__AUTH__METHOD`/`RADARR__AUTH__REQUIRED` already force the login wall
on from first boot, but Radarr has no environment variable for the
username/password itself.

Right after deploying, whoever opens the public URL first gets to set that
username/password, so go set it yourself before anyone else can:
Settings → General → Security → set a username and password → Save.

Until that first login happens, the account is unclaimed and open to
whoever gets there first, not fully private.
