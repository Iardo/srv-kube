---
name: local-automation
description: Anything the user would have to do by hand on a VPS must be automated and persisted in the repo instead.
---

# Local Automation

## General Rules

- A config the user wants to keep must live in the repo and reach the server by itself on deploy or run
  - The user never creates a file on a VPS by hand, `data/` is not in git so it is never the place for one
- Before giving a manual command, look for the automatic way first
  - A setting for one host goes in `host/<host>/<service>/`, read by the service's script or mounted by its compose
  - A script that needs the host name reads `SRV_HOST`, `backup.py --host` sets it for every `task/data-backup.sh`
  - A one-time setup goes into a `task/` script wired in `komodo-stk.toml`, see `local-services`
  - A leftover on a server, like a stale link or folder, is cleaned by the code that created it
- A manual command is allowed only when it cannot be automated
  - Example: a change to the system outside the repo that a `task/` script cannot do, with the reason it cannot
  - Say why it cannot be automated, in one line, before giving the command
- Giving diagnostic commands to read state is fine, the rule is about steps the user must repeat or remember
