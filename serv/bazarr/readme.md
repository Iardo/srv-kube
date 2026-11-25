# Bazarr

Subtitle manager, pairs with Sonarr/Radarr.

## Security: enable authentication immediately after first login

Bazarr has no environment variable or pre-seedable config for this, its auth
setting only lives in `config.yaml` inside the `/config` volume, set through
its own UI after it's already running.

Right after deploying, go to Settings → General → Security → Authentication,
set it to "Forms (Login Page)", then set a username and password → Save.

Until that's done, anyone who reaches the public URL has full read/write
access, including the Sonarr/Radarr API keys stored in its settings.
