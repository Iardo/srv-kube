# Update Komodo

Use it to move Core and every Periphery to a new version.
Both must have the same version, or Core refuses the connection.

## Change the repo

| File                               | What to change                            |
|------------------------------------|-------------------------------------------|
| `serv/komodo/docker-compose.yml`   | The tags of `komodo-core` and Periphery   |
| `serv/komodo/periphery.dockerfile` | The digest of the official image          |

Find the other places that name the current version, the readmes among them.

```bash
grep -rn "<current-version>" --include='*.md' --include='*.yml' --include='*.dockerfile' .
```

Get the new digest.

```bash
docker buildx imagetools inspect ghcr.io/moghtech/komodo-periphery:<version> | grep Digest
```

Commit and push.

## Update each host

1. The host of Core, a change to `serv/komodo` is applied with `./start.py`, never with a Deploy.
2. Each VPS, run the install script again with the new version, the config is kept.

```bash
curl -sSL https://raw.githubusercontent.com/moghtech/komodo/main/scripts/setup-periphery.py \
  | sudo python3 - --version v<version>
sudo systemctl restart periphery
```

3. The Mac mini, its Periphery comes from the dotfiles repo, see its runbook `recover-macmini-docker.md`.

## Check

Every Server is `Connected` in Komodo, with the new version.
