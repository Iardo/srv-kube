# Outline

Wiki / knowledge base.

## Security: sign-in provider, via Authentik (OIDC)

Outline has no username/password login of its own, it's 100% federated.
This repo wires its generic-OIDC block to Authentik (`serv/authentik`),
deployed on its own host, not necessarily the same one Outline runs on.
`OUTLINE_SECRET_KEY`/`OUTLINE_UTILS_SECRET` are session/crypto secrets,
not credentials, they don't gate access by themselves,
the six `OUTLINE_OIDC_*` vars below are what actually does.

A Provider and an Application are a 1:1 pair in Authentik,
its "Create Application" form only lets you pick a single Provider.
Every separate host that runs its own Outline instance has a different
domain and redirect URI, so each one needs its own Provider and its own
Application, there's no way to share one Application across several hosts.
Repeat every section below once per host.

### Authentik: provider

1. **Applications → Providers → Create**, type "OAuth2/OpenID Provider".
   - Name: something that identifies the host this is for,
     e.g. `outline-<host-a>` for a host named `<host-a>`.
   - Authorization flow: the default explicit-consent flow.
   - Client type: `Confidential`.
   - Redirect URIs: `https://<that host's OUTLINE_DOMAIN>/auth/oidc.callback`,
     exactly that path, Outline doesn't accept anything else.
   - Signing key: Authentik's default self-signed certificate is fine.
   - Scopes aren't a field on this form, they come from Scope Mappings
     instead, see the next step.
2. Still on that Provider, edit it after creating it if the field wasn't on
   the creation screen, check
   **Advanced protocol settings → Scope Mappings**.
   Authentik ships `email`, `openid` and `profile` mappings selected by
   default, that's exactly what Outline needs,
   don't remove any of them.
   If this Provider somehow has none selected, add those three back.

### Authentik: application

3. **Applications → Applications → Create**, name it to match,
   e.g. `outline-<host-a>`.
   Give it a matching slug, the slug becomes part of the discovery URL
   in the next section, so keep it short and host-specific.
   Set **Proveedor** to the Provider from the previous section,
   assign whichever group should be allowed to log into Outline.

### Authentik: credentials and endpoints

4. Copy each Provider's **Client ID** and **Client Secret**, Authentik
   shows these on the Provider's own edit screen, truncated in the list
   view, open it to see the full value.
5. Get the actual endpoint URLs from Authentik's own discovery document,
   one per Application/host:
   `https://<authentik-domain>/application/o/<that host's app slug>/.well-known/openid-configuration`.
   Take `authorization_endpoint`, `token_endpoint`, `userinfo_endpoint`,
   and `end_session_endpoint` from there,
   don't guess the paths by hand, they've changed across Authentik versions.

### This host's secrets

Fill in this host's `.env-secrets.local`, using that same host's own
Provider/Application pair from above, not another host's:
```
OUTLINE_OIDC_CLIENT_ID=<client id from step 4>
OUTLINE_OIDC_CLIENT_SECRET=<client secret from step 4>
OUTLINE_OIDC_AUTH_URI=<authorization_endpoint from step 5>
OUTLINE_OIDC_TOKEN_URI=<token_endpoint from step 5>
OUTLINE_OIDC_USERINFO_URI=<userinfo_endpoint from step 5>
OUTLINE_OIDC_LOGOUT_URI=<end_session_endpoint from step 5>
```
For example, for a host named `host-a` with Outline on
`wiki.host-a.example.com` and Authentik on `auth.example.com`,
with an Application slug of `outline-host-a`:
```
OUTLINE_OIDC_CLIENT_ID=4f8c1b9a6e2d47f1a3c5
OUTLINE_OIDC_CLIENT_SECRET=p7Qz2sVh9mKd4LtRxYbN8eUgAwJcFoIs1XnZk3rM6vD0hWq
OUTLINE_OIDC_AUTH_URI=https://auth.example.com/application/o/authorize/
OUTLINE_OIDC_TOKEN_URI=https://auth.example.com/application/o/token/
OUTLINE_OIDC_USERINFO_URI=https://auth.example.com/application/o/userinfo/
OUTLINE_OIDC_LOGOUT_URI=https://auth.example.com/application/o/outline-host-a/end-session/
```
The client ID/secret are whatever Authentik generated for that Provider,
never type your own.
The four URIs come straight from that Application's own discovery
document, the paths above are only illustrative, always copy the real
ones instead of typing them by hand, see the previous section.

Then redeploy Outline.
All four URIs are real public HTTPS URLs through Authentik's own Caddy
route on its own host, not a Docker-internal address,
Outline and Authentik don't need to run on the same VPS.
