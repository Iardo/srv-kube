# Kaneo

Project management app (tasks/boards).

## Notes

- The image is built on deploy from the official 2.52.0 image, with the web app rebuilt from the same release plus a small patch.
  - `code/web/ui.patch` sorts the workspace switcher by name, ignoring case, so the Ctrl+1 to Ctrl+9 shortcuts keep their numbers when a workspace is added.
  - To update, change the image digest and `COMMIT` in `code/web/dockerfile` to the same release and check the patch still applies.

## File uploads (optional)

Needs `serv/silo` deployed on the same host, as Kaneo's S3-compatible storage backend. Without it, uploads just show "Upload not configured" in the UI, everything else still works.

Setup:
1. Add `serv/silo` to this host's include list.
2. Set `SILO_DOMAIN` and `SILO_CORS_ORIGIN` in this host's `.env` (Override section).
   `SILO_DOMAIN` must match Caddy's own auto-generated route for `serv/silo`,
   always `silo.<CADDY_DOMAIN>`, e.g. `silo.example.com`, not a freely chosen name,
   Caddy has no way to serve a different one.
   `SILO_CORS_ORIGIN` must be this service's own public origin,
   e.g. `https://kaneo.example.com`.
3. Deploy, then follow `serv/silo/readme.md`'s first-run setup,
   bucket, policy, dedicated user, access key.
4. Fill in `KANEO_S3_BUCKET`, `KANEO_S3_ACCESS_KEY_ID`, `KANEO_S3_SECRET_ACCESS_KEY`
   in this host's `.env-secrets.local` with the values from the previous step,
   then redeploy Kaneo.
