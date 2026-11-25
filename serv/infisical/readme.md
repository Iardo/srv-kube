# Infisical

Self-hosted secrets manager.

## `INSTANCE_SETUP_TOKEN`

Without this token, whoever reaches a freshly-deployed instance first can
create the super-admin account and take it over. This closes that known
Infisical hardening gap. The value is already auto-generated in
`source/serv.py`'s envs_list (`INFISICAL_SETUP_TOKEN`, `GENERATE_HEX16`),
no manual action needed, just enter it on Infisical's own setup screen
when creating the super-admin account.

This var was renamed from `INITIAL_SETUP_ACTIVATION_TOKEN` to
`INSTANCE_SETUP_TOKEN` in a recent Infisical release. If the pinned
version's setup screen (`v0.165.2`) doesn't ask for a token under this
name, check Infisical's own self-hosting docs for that version, it may
still expect the old var name instead.
