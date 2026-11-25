# SilverBullet

Note-taking app.

## Security

`SILVERBULLET_USER` (`SB_USER`, `username:password` form) is SilverBullet's
real, working native login, correctly wired. The value shipped in
`source/serv.py` is a dummy (`admin:admin`), make sure this host's
`.env-secrets.local` has it rotated to a real generated password before
exposing this service publicly, same as any other `# Dummy`-tagged
credential in this repo.
