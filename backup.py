#!/usr/bin/env python3

import argparse
import os
import sys

from source.host import Host, host_dir
from source.struct.backup import Backup

# Main
# ----------------------
# enables ansi escape characters in terminal
# required for terminals like cmd.exe in windows
os.system("")

def main():
    parser = argparse.ArgumentParser(description='Runs the "task/data-backup.sh" script for every service, or just one, or restores one backup file back into a service.')
    parser.add_argument("--only", type=str, required=False, help='The name of a single service to back up or restore.')
    parser.add_argument("--restore", type=str, required=False, help='Path to a backup file to restore. Needs --only to say which service it goes into.')
    parser.add_argument("--restore-last", action="store_true", required=False, help='Restores the newest backup file instead of picking one by hand. Needs --only.')
    parser.add_argument("--host", type=str, required=False, help='Only back up the services this host deploys, read from its "komodo-dpl.yml". Without it, every service in serv/ is tried.')
    args = parser.parse_args()

    services = None
    if args.host:
        if not os.path.isdir(os.path.join(host_dir, args.host)):
            print(f'{args.host}: no such host, check host/ for the right name')
            sys.exit(1)
        services = Host.conf_read(args.host, ('docker-compose.yml', 'komodo-dpl.yml'))
        # The task scripts inherit it, to read their own settings from "host/<host>/<service>/".
        os.environ['SRV_HOST'] = args.host

    if args.only and not Backup.exists(args.only):
        print(f'{args.only}: no such service, check serv/ for the right name')
        sys.exit(1)

    if args.restore or args.restore_last:
        if not args.only:
            print('--restore/--restore-last needs --only, to say which service to restore into')
            sys.exit(1)

        archive = args.restore
        if args.restore_last:
            archive = Backup.latest_archive(args.only)
            if not archive:
                print(f'{args.only}: no backup file found')
                sys.exit(1)

        Backup.restore(args.only, archive)
        return

    failed = Backup.run(args.only, services)
    if failed:
        print(f'Backup failed for: {", ".join(failed)}')
        sys.exit(1)

main()
