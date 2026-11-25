# Silo

S3-compatible object storage (a maintained MinIO fork). Used here as Kaneo's file/image upload backend, see `serv/kaneo/readme.md` for the connection steps.

## Before first deploy

Set `SILO_CORS_ORIGIN` in this host's `.env` (Override section) to Kaneo's exact public origin, e.g. `https://kaneo.example.com`. It must match scheme and port exactly, or browser uploads get rejected by CORS.

## Admin console

Bound to loopback only. On a host that includes `serv/caddy` and `serv/tinyauth`, it is served at `silo-panel.<domain>` behind Tinyauth, see `serv/caddy/readme.md`.

Without them, reach it through an SSH tunnel, run from your own machine, not inside the VPS:
```
ssh -L 9001:127.0.0.1:<SILO_PANEL> <host>
```
Example, for a VPS at `203.0.113.10` where this host's `.env` has `SILO_PANEL=23001`:
```
ssh -L 9001:127.0.0.1:23001 root@203.0.113.10
```
- `9001`, the port on your own machine, matches the `http://localhost:9001` below, change it only if `9001` is already taken on your machine.
- `127.0.0.1:23001`, the console's address as seen from inside the VPS, `127.0.0.1` here always stays literal, `23001` is this host's actual `SILO_PANEL` value.
- `root@203.0.113.10`, whatever you normally type to SSH into that VPS, a user and an IP, or an alias from your own `~/.ssh/config`.

Then, while that command keeps running (or at the Tinyauth address above), open `http://localhost:9001` in your browser and sign in with `silo-admin` / the generated `SILO_ROOT_PASSWORD`.

## First-run setup

1. Create a private bucket, any name works, e.g. `<service>-<host>` to keep buckets identifiable, like `kaneo-<host>`.
   Leave anonymous access disabled.
2. Create a policy scoped to that bucket.
   Name it something descriptive, e.g. `<bucket>-rw`.
   Use two statements, one for the bucket itself and one for objects inside it:
   ```json
   {
       "Version": "2012-10-17",
       "Statement": [
           {
               "Effect": "Allow",
               "Action": [
                   "s3:GetBucketLocation",
                   "s3:ListBucket"
               ],
               "Resource": "arn:aws:s3:::<bucket>"
           },
           {
               "Effect": "Allow",
               "Action": [
                   "s3:GetObject",
                   "s3:PutObject",
                   "s3:DeleteObject"
               ],
               "Resource": "arn:aws:s3:::<bucket>/*"
           }
       ]
   }
   ```
3. Create a dedicated user, not the root admin, and attach that policy to it.
4. Create an access key for that user.
   Keep the generated Access Key/Secret Key, don't set your own.
   Leave "Restrict beyond user policy" off, the user's own policy already scopes it.
   Leave "Expiry" empty, this is a long-lived service credential,
   an unnoticed expiry would silently break uploads until renewed.
   Give it a descriptive "Name", e.g. `<bucket>-key`.
   Copy the Access Key and Secret Key now, the secret is never shown again.
5. Fill in `KANEO_S3_BUCKET`, `KANEO_S3_ACCESS_KEY_ID`, `KANEO_S3_SECRET_ACCESS_KEY`
   in Kaneo's host secrets with those values, see `serv/kaneo/readme.md`.
6. Close the SSH tunnel now if you used one, `Ctrl+C` in that terminal, the console isn't needed again
   unless you come back to change a bucket/policy/user later.
7. Redeploy Kaneo so it picks up the new env values.
   This is the last step, uploads should work right after.
