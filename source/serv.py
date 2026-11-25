#!/usr/bin/env python3

import os
import subprocess

# A value starting with "GENERATE:" is never generated here: Secret.build()
# writes it out empty, and "utils/task/task-secrets-fill.sh" fills it in on
# the host itself (first deploy), so the real value never gets committed.
GENERATE_HEX32 = 'GENERATE:hex32'
GENERATE_HEX16 = 'GENERATE:hex16'
GENERATE_BASE64_32 = 'GENERATE:base64-32'

# Hashes another var's own already-resolved value instead of generating a new
# one, for a bcrypt hash, not the plaintext password. That var must come first
# in the same service's list below, "task-secrets-fill.sh" resolves top to
# bottom. Doubles every "$" in the hash, for a value consumed through a
# docker-compose "environment:" entry (see "serv/tinyauth/docker-compose.yml"),
# whose own "${VAR}" interpolation mangles a lone "$" in the substituted value.
def GENERATE_BCRYPT_ESCAPED(var: str):
    return f'GENERATE:bcrypt-escaped:{var}'

class Service:
    serv_list: dict = {
        'acme-sh': [],
        'actual': ['web-http'],
        'adguard-home': ['web-http', 'panel', 'dns-tcp', 'dns-udp'],
        'affine': ['web-http', 'database', 'cache'],
        'aria2-pro': ['web-http', 'rpc', 'muse-tcp', 'muse-udp'],
        'astral': ['web-http'],
        'authentik': ['web-http', 'database', 'cache'],
        'azimutt': ['web-http', 'database', 'gateway'],
        'bazarr': ['web-http'],
        'beszel': ['web-http'],
        'bugsink': ['web-http'],
        'caddy': ['web-http', 'web-https', 'web-ui-http', 'web-ui-api'],
        'calagopus': ['web-http'],
        'calagopus-wings': ['api', 'sftp'],
        'changedetection': ['web-http'],
        'cloudbeaver': ['web-http'],
        'comfyui': ['web-http'],
        'coolify': ['web-http', 'realtime', 'realtime-metrics'],
        'copyparty': ['web-http'],
        'crafty': ['web-http', 'web-https', 'dynmap', 'bedrock'],
        'cronicle': ['web-http'],
        'cronjob-org': ['web-http', 'database-master', 'database-node'],
        'dagu': ['web-http'],
        'dnsmasq': ['dns'],
        'dockge': ['web-http'],
        'docmost': ['web-http', 'database', 'cache'],
        'docuseal': ['web-http'],
        'dozzle': ['web-http'],
        'drawdb': ['web-http'],
        'epicstore-claimer': ['server'],
        'excalidraw': ['web-http'],
        'filebrowser': ['web-http'],
        'firefly3': ['web-http', 'database'],
        'flood': ['web-http'],
        'forgejo': ['web-http', 'ssh'],
        'frp-client': [],
        'frp-server': ['tunnel', 'vhost-http', 'panel'],
        'gatus': ['web-http'],
        'github-stars-manager': ['web-http'],
        'gitlab': ['web-http', 'ssh'],
        'grafana': ['web-http'],
        'grimoire': ['web-http'],
        'grist': ['web-http'],
        'guacamole': ['web-http', 'database'],
        'ha-fusion': ['web-http'],
        'hoard': ['web-http'],
        'home-assistant': ['web-http'],
        'homepage': ['web-http'],
        'immich': ['web-http'],
        'infisical': ['web-http'],
        'it-tools': ['web-http'],
        'jackett': ['web-http'],
        'jellyfin': ['web-http', 'web-https', 'discovery', 'dlna'],
        'kaneo': ['web-http', 'database'],
        'kavitareader': ['web-http'],
        'komodo': ['web-http', 'web-https', 'database', 'ferretdb'],
        'lan-cache': ['web-http', 'web-https', 'dns-tcp', 'dns-udp'],
        'linkace': ['web-http', 'database', 'cache'],
        'linkwarden': ['web-http', 'database'],
        'linuxgsm': [],
        'llamacpp': ['web-http'],
        'maddy': ['smtp-submission'],
        'marquez': ['web-http', 'api', 'api-admin', 'database'],
        'mealie': ['web-http'],
        'memos': ['web-http'],
        'mirotalksfu': ['web-http'],
        'monica': ['web-http', 'database'],
        'moodist': ['web-http'],
        'mumble': ['voice'],
        'n8n': ['web-http', 'database'],
        'netbootxyz': ['web-http', 'assets-http', 'tftp'],
        'netdata': ['web-http'],
        'nginx-proxy-manager': ['web-http', 'web-https', 'panel'],
        'notesnook': ['server', 'identity', 'events', 'monograph', 'minio-api', 'minio-web', 'database'],
        'ntfy': ['web-http'],
        'nut-web-ui': ['web-http'],
        'open-project': ['web-http', 'database'],
        'opencloud': ['web-http'],
        'openhands': ['web-http'],
        'openwebui': ['web-http'],
        'outline': ['web-https', 'database', 'cache'],
        'overleaf': ['web-http', 'database', 'cache'],
        'pangolin': [],
        'paperless-ngx': ['web-http', 'database'],
        'passbolt': ['web-https'],
        'pelican': ['web-http'],
        'pelican-wings': ['api', 'sftp'],
        'penpot': ['web-http', 'database', 'cache', 'mailcatch'],
        'pi-alert': ['web-http'],
        'pihole': ['web-http', 'dns-tcp', 'dns-udp', 'dhcp'],
        'plakar': [],
        'plane': ['web-http'],
        'planka': ['web-http', 'database'],
        'portainer': ['web-http'],
        'pricebuddy': ['web-http'],
        'privatebin': ['web-http'],
        'prometheus': ['web-http'],
        'pterodactyl': ['web-http'],
        'pterodactyl-wings': ['api', 'sftp'],
        'quasar': ['web-https', 'agent-http'],
        'radarr': ['web-http'],
        'restic': [],
        'rill': ['web-http'],
        'romm': ['web-http'],
        'scrutiny': ['web-http', 'database'],
        'scrypted': ['web-http'],
        'sealskin': ['web-https'],
        'searxng': ['web-http'],
        'silo': ['web-http', 'panel'],
        'silverbullet': ['web-http'],
        'sist2': ['web-http', 'panel'],
        'soft-serve': ['ssh', 'web-http', 'stats', 'git-daemon'],
        'sonarr': ['web-http'],
        'sparkyfitness': ['web-http', 'database'],
        'speedtest-tracker': ['web-http'],
        'ssh-swifty': ['web-http'],
        'stalwart': ['web-https', 'smtp-submission', 'panel'],
        'stumpapp': ['web-http'],
        'termix': ['web-http'],
        'timetagger': ['web-http'],
        'tinyauth': ['web-http'],
        'tldraw': ['web-http'],
        'traefik': ['web-http', 'web-https', 'panel'],
        'transmission': ['web-http', 'peer-tcp', 'peer-udp'],
        'trilium-next': ['web-http'],
        'trudesk': ['web-http', 'database', 'elasticsearch', 'elasticsearch-transport'],
        'turnstone': ['web-http'],
        'twenty': ['web-http', 'database', 'cache'],
        'umami': ['web-http'],
        'upsnap': ['web-http'],
        'uptime-kuma': ['web-http'],
        'warpgate': ['web-https', 'ssh', 'mysql'],
        'webcheck': ['web-http'],
        'wikijs': ['web-http', 'web-https', 'database'],
        'wilik': ['web-http'],
        'wireguard': ['vpn'],
        'wireguard-easy': ['vpn', 'web-http'],
        'wishlist-brandxn': ['web-http'],
        'wishlist-cmintey': ['web-http'],
        'wolf': [],
        'woodpecker': ['web-http'],
        'workout-tracer': ['web-http', 'database'],
        'zeroclaw': ['web-http'],
        'zigbee2mqtt': ['web-http'],
    }

    '''
    Admin panels with no login of their own, or none worth trusting alone, bound to
    loopback in their own compose file. "source/caddy.py" reaches each one by container
    name over the shared "caddy" network and always puts it behind tinyauth,
    see "serv/caddy/readme.md". Value: container name and internal port, and the subdomain.
    '''
    panel_list: dict = {
        'frp-server': ('frp-server:7500', 'frp-panel'),
        'silo': ('silo:9001', 'silo-panel'),
    }

    '''
    Secret variables each service needs, with dummy values.
    '''
    envs_list: dict = {
        'acme-sh': [
            # DNS-01 challenge against Cloudflare, needs a token scoped to
            # "Zone:DNS:Edit" on the zone being validated, see readme.md.
            ('ACME_SH_CF_TOKEN', ' # Fill-in, see serv/acme-sh/readme.md'),
        ],
        'affine': [
            ('AFFINE_POSTGRESQL_PASS', GENERATE_HEX32),
        ],
        'aria2-pro': [
        ],
        'astral': [
            ('ASTRAL_GITHUB_CLIENT_ID', ' # Fill-in, see serv/astral/readme.md'),
            ('ASTRAL_GITHUB_CLIENT_SECRET', ' # Fill-in, see serv/astral/readme.md'),
        ],
        'authentik': [
            ('AUTHENTIK_SECRET_KEY', GENERATE_HEX32),
            ('AUTHENTIK_POSTGRESQL__USER', 'authentik # Do not change'),
            ('AUTHENTIK_POSTGRESQL__PASSWORD', 'authentik # Do not change'),
        ],
        'azimutt': [
            ('AZIMUTT_SECRET_KEY_BASE', GENERATE_HEX32),
            ('AZIMUTT_POSTGRES_USER', 'azimutt # Do not change'),
            ('AZIMUTT_POSTGRES_PASS', 'azimutt # Do not change'),
        ],
        'beszel': [
            ('BESZEL_AGENT_TOKEN', 'changeme # Dummy, "Add System" > Token'),
            ('BESZEL_AGENT_KEY', 'changeme # Dummy, "Add System" > Public Key'),
        ],
        'bugsink': [
            ('BUGSINK_SECRET_KEY', GENERATE_HEX32),
            ('BUGSINK_CREATE_SUPERUSER', ' # Fill-in, see serv/bugsink/readme.md'),
            ('BUGSINK_POSTGRESQL_USER', 'bugsink # Do not change'),
            ('BUGSINK_POSTGRESQL_PASS', 'bugsink # Do not change'),
        ],
        'calagopus': [
            ('CALAGOPUS_APP_ENCRYPTION_KEY', GENERATE_BASE64_32),
            ('CALAGOPUS_POSTGRES_USER', 'calagopus # Do not change'),
            ('CALAGOPUS_POSTGRES_PASS', 'calagopus # Do not change'),
        ],
        'caddy': [
            ('CADDY_UI_USER', 'admin # Dummy'),
            ('CADDY_UI_PASS', 'admin # Dummy'),
            ('CADDY_UI_JWT_SECRET', GENERATE_HEX32),
        ],
        'comfyui': [
            ('COMFYUI_CIVITAI_API_KEY', ' # Fill-in, optional, civitai.com > Security & Apps > API Keys'),
        ],
        'coolify': [
            ('COOLIFY_APP_KEY', GENERATE_BASE64_32),
            ('COOLIFY_POSTGRESQL_USER', 'coolify # Do not change'),
            ('COOLIFY_POSTGRESQL_PASS', 'coolify # Do not change'),
            ('COOLIFY_REDIS_PASS', 'coolify # Dummy'),
            ('COOLIFY_PUSHER_APP_ID', GENERATE_HEX32),
            ('COOLIFY_PUSHER_APP_KEY', GENERATE_HEX32),
            ('COOLIFY_PUSHER_APP_SECRET', GENERATE_HEX32),
            ('COOLIFY_ROOT_USERNAME', 'admin # Dummy'),
            ('COOLIFY_ROOT_USER_EMAIL', 'admin@example.com # Dummy'),
            ('COOLIFY_ROOT_USER_PASSWORD', 'coolify # Dummy'),
        ],
        'copyparty': [
            ('COPYPARTY_ADMIN_USER', 'admin # Fill-in, pick the admin user'),
            ('COPYPARTY_ADMIN_PASS', GENERATE_HEX16),
        ],
        'cronjob-org': [
            ('CRONJOB_ORG_MYSQL_USER_MASTER', 'cronjoborg # Do not change'),
            ('CRONJOB_ORG_MYSQL_PASS_MASTER', 'cronjoborg # Do not change'),
            ('CRONJOB_ORG_MYSQL_USER_NODE', 'cronjoborg # Do not change'),
            ('CRONJOB_ORG_MYSQL_PASS_NODE', 'cronjoborg # Do not change'),
            ('CRONJOB_ORG_SESSION_TOKEN_SECRET', GENERATE_HEX32),
            ('CRONJOB_ORG_EMAIL_VERIFICATION_TOKEN_SECRET', GENERATE_HEX32),
            ('CRONJOB_ORG_LOST_PASSWORD_TOKEN_SECRET', GENERATE_HEX32),
            ('CRONJOB_ORG_ACCOUNT_CONFIRMATION_TOKEN_SECRET', GENERATE_HEX32),
            ('CRONJOB_ORG_VERP_SECRET', GENERATE_HEX32),
            ('CRONJOB_ORG_STATUS_BADGE_TOKEN_SECRET', GENERATE_HEX32),
        ],
        'dagu': [
            ('DAGU_ADMIN_PASSWORD', GENERATE_HEX32),
            ('DAGU_AUTH_TOKEN_SECRET', GENERATE_HEX32),
            ('DAGU_NTFY_TOKEN', 'changeme # Token of an ntfy user allowed to publish'),
        ],
        'docmost': [
            ('DOCMOST_APP_SECRET', GENERATE_HEX32),
            ('DOCMOST_POSTGRESQL_USER', 'docmost # Do not change'),
            ('DOCMOST_POSTGRESQL_PASS', 'docmost # Do not change'),
        ],
        'dozzle': [
            ('DOZZLE_ADMIN_PASSWORD', GENERATE_HEX32),
        ],
        'drawdb': [
        ],
        'excalidraw': [
        ],
        'firefly3': [
            ('FIREFLY3_APP_KEY', GENERATE_HEX16),
        ],
        'forgejo': [
            # Non-empty SECRET_KEY makes Forgejo set INSTALL_LOCK itself,
            # skipping the web install wizard on first boot.
            # Create the first admin user via CLI instead, see readme.md.
            ('FORGEJO_SECRET_KEY', GENERATE_HEX32),
        ],
        'frp-client': [
            # Must match "serv/frp-server"'s own host, see its readme.md.
            ('FRP_CLIENT_SERVER_ADDR', ' # Fill-in, see serv/frp-client/readme.md'),
            ('FRP_CLIENT_SERVER_PORT', ' # Fill-in, see serv/frp-client/readme.md'),
            # Must match "serv/frp-server"'s generated FRP_SERVER_AUTH_TOKEN exactly.
            ('FRP_CLIENT_AUTH_TOKEN', ' # Fill-in, see serv/frp-client/readme.md'),
        ],
        'frp-server': [
            ('FRP_SERVER_AUTH_TOKEN', GENERATE_HEX32),
        ],
        'github-stars-manager': [
            ('GITHUB_STARS_MANAGER_API_SECRET', GENERATE_HEX32),
            ('GITHUB_STARS_MANAGER_ENCRYPTION_KEY', GENERATE_HEX32),
        ],
        'gatus': [
            ('GATUS_NTFY_TOKEN', 'changeme # Token of an ntfy user allowed to publish'),
        ],
        'gitlab': [
            ('GITLAB_ROOT_PASSWORD', GENERATE_HEX16),
        ],
        'grafana': [
            ('GRAFANA_ADMIN_USER', 'admin # Do not change'),
            ('GRAFANA_ADMIN_PASSWORD', 'admin # Do not change'),
        ],
        'grist': [
            ('GRIST_SESSION_SECRET', GENERATE_HEX32),
        ],
        'guacamole': [
            ('GUACAMOLE_POSTGRESQL_USER', 'guacamole # Do not change'),
            ('GUACAMOLE_POSTGRESQL_PASS', 'guacamole # Do not change'),
        ],
        'ha-fusion': [
        ],
        'hoard': [
            ('HOARD_ADMIN_USER', 'admin # Do not change after first deploy'),
            ('HOARD_ADMIN_PASS', GENERATE_HEX32),
        ],
        'homepage': [
        ],
        'immich': [
            ('IMMICH_POSTGRESQL_USER', 'immich # Do not change'),
            ('IMMICH_POSTGRESQL_PASS', 'immich # Do not change'),
        ],
        'infisical': [
            ('INFISICAL_POSTGRESQL_USER', 'infisical # Do not change'),
            ('INFISICAL_POSTGRESQL_PASS', 'infisical # Do not change'),
            ('INFISICAL_ENCRYPTION_KEY', GENERATE_HEX16),
            ('INFISICAL_AUTH_SECRET', GENERATE_HEX32),
            ('INFISICAL_SETUP_TOKEN', GENERATE_HEX16),
        ],
        'it-tools': [
        ],
        'jackett': [
        ],
        'kaneo': [
            ('KANEO_AUTH_SECRET', GENERATE_HEX32),
            ('KANEO_POSTGRESQL_USER', 'kaneo # Do not change'),
            ('KANEO_POSTGRESQL_PASS', 'kaneo # Do not change'),
            ('KANEO_S3_BUCKET', ' # Fill-in, see serv/kaneo/readme.md'),
            ('KANEO_S3_ACCESS_KEY_ID', ' # Fill-in, see serv/kaneo/readme.md'),
            ('KANEO_S3_SECRET_ACCESS_KEY', ' # Fill-in, see serv/kaneo/readme.md'),
        ],
        'komodo': [
            ('KOMODO_DATABASE_USERNAME', 'admin # Do not change'),
            ('KOMODO_DATABASE_PASSWORD', 'admin # Do not change'),
        ],
        'linkace': [
            ('LINKACE_APP_KEY', GENERATE_BASE64_32),
            ('LINKACE_MYSQL_USER', 'linkace # Do not change'),
            ('LINKACE_MYSQL_PASS', 'linkace # Dummy'),
            # Deliberately not a dummy, and not meant to be hand-edited
            ('LINKACE_MYSQL_ROOT_PASS', GENERATE_HEX32),
            ('LINKACE_CACHE_PASS', 'linkace # Dummy'),
        ],
        'linkwarden': [
            ('LINKWARDEN_NEXTAUTH_SECRET', GENERATE_HEX32),
            ('LINKWARDEN_POSTGRES_USER', 'linkwarden # Do not change'),
            ('LINKWARDEN_POSTGRES_PASS', 'linkwarden # Do not change'),
        ],
        'llamacpp': [
        ],
        'marquez': [
            ('MARQUEZ_POSTGRESQL_PASS', 'marquez # Do not change'),
        ],
        'mealie': [
            ('MEALIE_DEFAULT_EMAIL', 'admin@mealie.local # Do not change after first deploy'),
            ('MEALIE_DEFAULT_PASSWORD', GENERATE_HEX32),
        ],
        'mirotalksfu': [
            ('MIROTALKSFU_JWT_SECRET', GENERATE_HEX32),
            ('MIROTALKSFU_API_KEY_SECRET', GENERATE_HEX32),
        ],
        'monica': [
            ('MONICA_APP_KEY', GENERATE_BASE64_32),
            ('MONICA_MYSQL_USER', 'monica # Do not change'),
            ('MONICA_MYSQL_PASS', 'monica # Do not change'),
        ],
        'moodist': [
        ],
        'mumble': [
            ('MUMBLE_SUPERUSER_PASSWORD', GENERATE_HEX32),
            ('MUMBLE_SERVER_PASSWORD', GENERATE_HEX32),
        ],
        'n8n': [
            ('N8N_POSTGRESQL_USER', 'n8n # Do not change'),
            ('N8N_POSTGRESQL_PASS', 'n8n # Do not change'),
            ('N8N_POSTGRESQL_USER_NON_ROOT', 'n8n # Do not change'),
            ('N8N_POSTGRESQL_PASS_NON_ROOT', 'n8n # Do not change'),
        ],
        'netbootxyz': [
        ],
        'netdata': [
        ],
        'nginx-proxy-manager': [
            ('NGINX_PROXY_MANAGER_ADMIN_EMAIL', 'admin@nginx-proxy-manager.local # Do not change after first deploy'),
            ('NGINX_PROXY_MANAGER_ADMIN_PASSWORD', GENERATE_HEX32),
        ],
        'notesnook': [
            ('NOTESNOOK_API_SECRET', GENERATE_HEX32),
            ('NOTESNOOK_MINIO_ROOT_USER', 'notesnook # Do not change'),
            ('NOTESNOOK_MINIO_ROOT_PASSWORD', 'notesnook # Do not change'),
        ],
        'ntfy': [
        ],
        'nut-web-ui': [
            ('NUT_WEB_UI_UPSD_PASS', 'changeme # Dummy, must match the existing NUT server\'s upsd.users password'),
        ],
        'open-project': [
            ('OPEN_PROJECT_POSTGRESQL_USER', 'openproject # Do not change'),
            ('OPEN_PROJECT_POSTGRESQL_PASS', 'openproject # Do not change'),
            ('OPEN_PROJECT_SECRET_KEY_BASE', GENERATE_HEX32),
            ('OPEN_PROJECT_SEED_ADMIN_PASSWORD', GENERATE_HEX32),
        ],
        'opencloud': [
            ('OPENCLOUD_ADMIN_PASSWORD', GENERATE_HEX32),
        ],
        'openhands': [
        ],
        'openwebui': [
            ('OPENWEBUI_SECRET_KEY', GENERATE_HEX32),
        ],
        'outline': [
            ('OUTLINE_SECRET_KEY', GENERATE_HEX32),
            ('OUTLINE_UTILS_SECRET', GENERATE_HEX32),
            ('OUTLINE_OIDC_CLIENT_ID', ' # Fill-in, see serv/outline/readme.md'),
            ('OUTLINE_OIDC_CLIENT_SECRET', ' # Fill-in, see serv/outline/readme.md'),
            ('OUTLINE_OIDC_AUTH_URI', ' # Fill-in, see serv/outline/readme.md'),
            ('OUTLINE_OIDC_TOKEN_URI', ' # Fill-in, see serv/outline/readme.md'),
            ('OUTLINE_OIDC_USERINFO_URI', ' # Fill-in, see serv/outline/readme.md'),
            ('OUTLINE_OIDC_LOGOUT_URI', ' # Fill-in, see serv/outline/readme.md'),
        ],
        'overleaf': [
            ('OVERLEAF_INVITE_TOKEN_SECRET', GENERATE_BASE64_32),
        ],
        'pangolin': [
            ('PANGOLIN_SERVER_SECRET', GENERATE_HEX32),
            ('PANGOLIN_BASE_DOMAIN', ' # Fill-in, see serv/pangolin/readme.md'),
            ('PANGOLIN_DASHBOARD_DOMAIN', ' # Fill-in, see serv/pangolin/readme.md'),
            ('PANGOLIN_LETSENCRYPT_EMAIL', ' # Fill-in, see serv/pangolin/readme.md'),
        ],
        'paperless-ngx': [
            ('PAPERLESS_NGX_POSTGRESQL_USER', 'paperlessngx # Do not change'),
            ('PAPERLESS_NGX_POSTGRESQL_PASS', 'paperlessngx # Do not change'),
            ('PAPERLESS_NGX_SECRET_KEY', GENERATE_HEX32),
        ],
        'passbolt': [
            ('PASSBOLT_POSTGRESQL_USER', 'passbolt # Do not change'),
            ('PASSBOLT_POSTGRESQL_PASS', 'passbolt # Do not change'),
            ('PASSBOLT_ADMIN_EMAIL', ' # Fill-in, see serv/passbolt/readme.md'),
            ('PASSBOLT_ADMIN_FIRSTNAME', ' # Fill-in, see serv/passbolt/readme.md'),
            ('PASSBOLT_ADMIN_LASTNAME', ' # Fill-in, see serv/passbolt/readme.md'),
        ],
        'pihole': [
            ('PIHOLE_WEBSERVER_API_PASSWORD', GENERATE_HEX32),
        ],
        'plane': [
            ('PLANE_SECRET_KEY', GENERATE_HEX32),
            ('PLANE_LIVE_SECRET', GENERATE_HEX32),
            ('PLANE_POSTGRESQL_USER', 'plane # Do not change'),
            ('PLANE_POSTGRESQL_PASS', 'plane # Do not change'),
            ('PLANE_MQ_USER', 'plane # Do not change'),
            ('PLANE_MQ_PASS', GENERATE_HEX32),
            ('PLANE_MINIO_ACCESS_KEY', GENERATE_HEX16),
            ('PLANE_MINIO_SECRET_KEY', GENERATE_HEX32),
        ],
        'planka': [
            ('PLANKA_SECRET_KEY', GENERATE_HEX32),
            ('PLANKA_DEFAULT_ADMIN_PASSWORD', GENERATE_HEX32),
            ('PLANKA_POSTGRES_USER', 'planka # Do not change'),
            ('PLANKA_POSTGRES_PASS', 'planka # Do not change'),
        ],
        'pricebuddy': [
            ('PRICEBUDDY_APP_KEY', GENERATE_BASE64_32),
            ('PRICEBUDDY_ADMIN_EMAIL', 'admin@example.com # Do not change after first deploy'),
            ('PRICEBUDDY_ADMIN_PASSWORD', GENERATE_HEX32),
            ('PRICEBUDDY_MYSQL_USER', 'pricebuddy # Do not change'),
            ('PRICEBUDDY_MYSQL_PASS', 'pricebuddy # Do not change'),
            # Deliberately not a dummy, and not meant to be hand-edited
            ('PRICEBUDDY_MYSQL_ROOT_PASS', GENERATE_HEX32),
        ],
        'pterodactyl': [
            ('PTERODACTYL_APP_KEY', GENERATE_BASE64_32),
            ('PTERODACTYL_HASHIDS_SALT', GENERATE_HEX32),
            ('PTERODACTYL_MYSQL_USER', 'pterodactyl # Do not change'),
            ('PTERODACTYL_MYSQL_PASS', 'pterodactyl # Do not change'),
        ],
        'restic': [
            ('RESTIC_REPOSITORY', ' # Fill-in, see serv/restic/readme.md'),
            ('RESTIC_PASSWORD', ' # Fill-in, see serv/restic/readme.md'),
            ('RESTIC_AWS_ACCESS_KEY_ID', ' # Fill-in, see serv/restic/readme.md'),
            ('RESTIC_AWS_SECRET_ACCESS_KEY', ' # Fill-in, see serv/restic/readme.md'),
        ],
        'romm': [
            ('ROMM_MYSQL_USER', 'romm # Do not change'),
            ('ROMM_MYSQL_PASS', 'romm # Do not change'),
            ('ROMM_AUTH_SECRET_KEY', GENERATE_HEX32),
        ],
        'silo': [
            ('SILO_ROOT_PASSWORD', GENERATE_HEX32),
        ],
        'silverbullet': [
            ('SILVERBULLET_USER', 'admin:admin # Dummy'),
        ],
        'sist2': [
        ],
        'soft-serve': [
            ('SOFT_SERVE_INITIAL_ADMIN_KEYS', ' # Fill-in, see serv/soft-serve/readme.md'),
        ],
        'sparkyfitness': [
            ('SPARKY_FITNESS_DB_PASSWORD', GENERATE_HEX32),
            ('SPARKY_FITNESS_APP_DB_PASSWORD', GENERATE_HEX32),
            ('SPARKY_FITNESS_API_ENCRYPTION_KEY', GENERATE_HEX32),
            ('SPARKY_FITNESS_BETTER_AUTH_SECRET', GENERATE_BASE64_32),
        ],
        'searxng': [
            ('SEARXNG_SECRET_KEY', GENERATE_HEX32),
        ],
        'speedtest-tracker': [
        ],
        'ssh-swifty': [
            ('SSH_SWIFTY_SHARED_KEY', GENERATE_HEX32),
        ],
        'stalwart': [
            ('STALWART_RECOVERY_ADMIN_PASSWORD', GENERATE_HEX32),
        ],
        'timetagger': [
            ('TIMETAGGER_CREDENTIALS', ' # Fill-in, username:bcrypt-hash, see serv/timetagger/readme.md'),
        ],
        'tinyauth': [
            ('TINYAUTH_ADMIN_PASSWORD', GENERATE_HEX32),
            ('TINYAUTH_ADMIN_PASSWORD_HASH', GENERATE_BCRYPT_ESCAPED('TINYAUTH_ADMIN_PASSWORD')),
        ],
        'tldraw': [
        ],
        'transmission': [
        ],
        'turnstone': [
            ('TURNSTONE_JWT_SECRET', GENERATE_HEX32),
            ('TURNSTONE_POSTGRESQL_USER', 'turnstone # Do not change'),
            ('TURNSTONE_POSTGRESQL_PASS', 'turnstone # Do not change'),
        ],
        'twenty': [
            ('TWENTY_POSTGRESQL_USER', 'twenty # Do not change'),
            ('TWENTY_POSTGRESQL_PASS', 'twenty # Do not change'),
            ('TWENTY_ENCRYPTION_KEY', GENERATE_HEX32),
            ('TWENTY_FALLBACK_ENCRYPTION_KEY', GENERATE_HEX32),
            ('TWENTY_APP_SECRET', GENERATE_HEX32),
        ],
        'umami': [
            ('UMAMI_POSTGRESQL_USER', 'umami # Do not change'),
            ('UMAMI_POSTGRESQL_PASS', 'umami # Do not change'),
            ('UMAMI_APP_SECRET', GENERATE_HEX32),
            ('UMAMI_TWO_FACTOR_ENCRYPTION_KEY', GENERATE_HEX32),
        ],
        'uptime-kuma-auto': [
            ('UPTIME_KUMA_AUTO_KUMA_URL', ' # Fill-in, see serv/uptime-kuma-auto/readme.md'),
            ('UPTIME_KUMA_AUTO_KUMA_USER', ' # Fill-in, see serv/uptime-kuma-auto/readme.md'),
            ('UPTIME_KUMA_AUTO_KUMA_PASS', ' # Fill-in, see serv/uptime-kuma-auto/readme.md'),
        ],
        'webcheck': [
        ],
        'wikijs': [
            ('WIKIJS_POSTGRES_USER', 'wikijs # Do not change'),
            ('WIKIJS_POSTGRES_PASS', 'wikijs # Do not change'),
        ],
        'wilik': [
            ('WILIK_SECRET_KEY', GENERATE_HEX32),
        ],
        'wireguard-easy': [
            ('WIREGUARD_EASY_PASSWORD_HASH', '$$2a$$12$$dGVzdGluZ2R1bW15aGFzaHZhbHVlMTIzNDU2 # Dummy, generate a real one with: docker run ghcr.io/wg-easy/wg-easy wgpw yourpassword'),
        ],
        'woodpecker': [
            ('WOODPECKER_GITEA_CLIENT', ' # Fill-in, see serv/woodpecker/readme.md'),
            ('WOODPECKER_GITEA_SECRET', ' # Fill-in, see serv/woodpecker/readme.md'),
            ('WOODPECKER_AGENT_SECRET', GENERATE_HEX32),
            ('WOODPECKER_ADMIN', ' # Fill-in, see serv/woodpecker/readme.md'),
        ],
        'workout-tracer': [
            ('WORKOUT_TRACER_POSTGRESQL_USER', 'workouttracer # Do not change'),
            ('WORKOUT_TRACER_POSTGRESQL_PASS', 'workouttracer # Do not change'),
            ('WORKOUT_TRACER_JWT_ENCRYPTION_KEY', GENERATE_HEX32),
        ],
        'zeroclaw': [
            ('ZEROCLAW_OPENROUTER_API_KEY', 'sk-or-v1-changeme # Dummy, replace with a real OpenRouter API key'),
        ],
        'zigbee2mqtt': [
            ('ZIGBEE2MQTT_FRONTEND_AUTH_TOKEN', GENERATE_HEX32),
            ('ZIGBEE2MQTT_DEVICE', ' # Fill-in, see serv/zigbee2mqtt/readme.md'),
        ],
    }

    '''
    Initializes services with an init.sh file
    '''
    @staticmethod
    def init(user_conf: list):
        serv_path = os.path.dirname(__file__)
        serv_path = os.path.join(serv_path, '..', 'serv')
        serv_path = os.path.abspath(serv_path)

        for path, subdirs, files in os.walk(serv_path):
            for subdir in subdirs:
                subdir_path = os.path.join(serv_path, subdir)
                if not subdir in user_conf:
                    continue
                for file in os.listdir(subdir_path):
                    file_init = os.path.join(subdir_path, 'init.sh')
                    if os.path.exists(file_init):
                        if subdir in Service.serv_list:
                            subprocess.call(["sh", "-c", file_init])
                    break
            break

    '''
    Executes post install tasks for services
    '''
    @staticmethod
    def post(user_conf: list):
        serv_path = os.path.dirname(__file__)
        serv_path = os.path.join(serv_path, '..', 'serv')
        serv_path = os.path.abspath(serv_path)

        for path, subdirs, files in os.walk(serv_path):
            for subdir in subdirs:
                subdir_path = os.path.join(serv_path, subdir)
                if not subdir in user_conf:
                    continue
                for file in os.listdir(subdir_path):
                    task_chmod = os.path.join(subdir_path, 'task', 'data-set-permissions.sh')
                    if os.path.exists(task_chmod):
                        if subdir in Service.serv_list:
                            subprocess.call(["sh", "-c", task_chmod], stdout=subprocess.DEVNULL)
                    break
            break
    