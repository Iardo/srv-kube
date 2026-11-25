# Mumble

Low latency voice chat server, only the server runs here, people connect with the Mumble client.

## Connect

Host: this host's address.\
Port: `MUMBLE_VOICE`, in this host's `.env`, TCP and UDP.\
Server password: `MUMBLE_SERVER_PASSWORD`, in this host's `.env-secrets.local`.

The client asks for a port, it does not need to be the default `64738`.

## Admin

Log in with the username `SuperUser` and the password `MUMBLE_SUPERUSER_PASSWORD`,
then create channels and give your own account the admin group from the client.

## Notes

- Caddy cannot proxy this, Mumble is not HTTP, open `MUMBLE_VOICE` in the firewall for TCP and UDP.
- Not a web service, so it gets no subdomain.
