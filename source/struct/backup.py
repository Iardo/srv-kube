#!/usr/bin/env python3

import os
import re
import subprocess


serv_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', 'serv'))
link_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', 'data', 'backup'))
TIMESTAMP_PATTERN = re.compile(r'^\d{4}\.\d{2}\.\d{2}-\d{2}\.\d{2}\.\d{2}')

class Backup:
    '''
    Checks a service name is real, "serv/<name>" exists.
    '''
    @staticmethod
    def exists(serv: str):
        return os.path.isdir(os.path.join(serv_dir, serv))

    '''
    Runs every service's "task/data-backup.sh" script.
    A service with no such script is just skipped,
    same as one outside "services" (the host's own list) when that is given.
    Once a script exits 0, the older backups of that service are deleted,
    a failed one leaves them alone so the last good backup is never lost.
    Every service runs even if one fails, the names of the failed ones are returned.
    '''
    @staticmethod
    def run(only: str = None, services: list = None):
        failed = []
        if services is not None and not only:
            Backup.unlink_stale(services)
        for serv in sorted(os.listdir(serv_dir)):
            if only and serv != only:
                continue
            if services is not None and serv not in services:
                continue

            task = os.path.join(serv_dir, serv, 'task', 'data-backup.sh')
            if not os.path.exists(task):
                continue

            print(f'{serv}: backing up ...')
            code = subprocess.call(['bash', task])
            if code != 0:
                print(f'{serv}: backup failed (exit {code}), keeping the previous one')
                failed.append(serv)
                continue
            Backup.link(serv)
            Backup.clean(serv)
        return failed

    '''
    Keeps only the newest backup run in "serv/<service>/data/backup",
    every file of a run shares the same leading timestamp.
    Files with no timestamp, like restore logs, are never touched.
    The history lives in restic and in "/var/backups/srv-kube", not here.
    '''
    @staticmethod
    def clean(serv: str):
        folder = os.path.join(serv_dir, serv, 'data', 'backup')
        if not os.path.isdir(folder):
            return

        runs = {}
        for name in os.listdir(folder):
            match = TIMESTAMP_PATTERN.match(name)
            path = os.path.join(folder, name)
            if match and os.path.isfile(path):
                runs.setdefault(match.group(0), []).append(path)

        for timestamp in sorted(runs)[:-1]:
            for path in runs[timestamp]:
                os.remove(path)

    '''
    Removes the "data/backup/<service>" links of services that are no longer deployed,
    otherwise "task-sync-backups.sh" keeps following them and recreating their folder.
    '''
    @staticmethod
    def unlink_stale(services: list):
        if not os.path.isdir(link_dir):
            return
        for name in os.listdir(link_dir):
            path = os.path.join(link_dir, name)
            if os.path.islink(path) and name not in services:
                os.remove(path)

    '''
    Points "data/backup/<service>" to "serv/<service>/data/backup",
    so all services' backups show up in one place at the root.
    Skipped if the service has no backup folder yet, or the link is already there.
    '''
    @staticmethod
    def link(serv: str):
        target = os.path.join(serv_dir, serv, 'data', 'backup')
        link = os.path.join(link_dir, serv)

        if not os.path.isdir(target):
            return
        if os.path.islink(link) or os.path.exists(link):
            return

        os.makedirs(link_dir, exist_ok=True)
        os.symlink(os.path.relpath(target, link_dir), link)

    '''
    Restores one backup file into a service.
    Looks for "task/data-restore.sh" first,
    falls back to "task/data-import.sh" if that one doesn't exist.
    What "archive" should look like depends on that script,
    most want the full path to the backup file,
    a few ask for the filename themselves once they start.
    '''
    @staticmethod
    def restore(serv: str, archive: str):
        task = os.path.join(serv_dir, serv, 'task', 'data-restore.sh')
        if not os.path.exists(task):
            task = os.path.join(serv_dir, serv, 'task', 'data-import.sh')
        if not os.path.exists(task):
            print(f'{serv}: no restore script found')
            return

        archive = Backup.find_archive(serv, archive)

        print(f'{serv}: restoring ...')
        subprocess.call(['bash', task, archive])

    '''
    Just a filename, like "2026.01.01-00.00.00-data.tar.gz",
    is looked up inside the service's own "data/backup" folder.
    A path that already points to a real file is left as it is.
    '''
    @staticmethod
    def find_archive(serv: str, archive: str):
        if os.path.isfile(archive):
            return os.path.abspath(archive)

        candidate = os.path.join(serv_dir, serv, 'data', 'backup', archive)
        if os.path.isfile(candidate):
            return candidate

        return archive

    '''
    Finds the newest backup file for a service.
    Restore logs (files ending in "-restore.txt") are skipped,
    they live in the same folder but aren't backups.
    Some services (open-project) write more than one file per run,
    like a database dump plus separate raw-data tarballs,
    only the "-database.sql" one is what data-restore.sh actually reads,
    so that one is preferred whenever it's there.
    Returns None if the service has no backup file yet.
    '''
    @staticmethod
    def latest_archive(serv: str):
        folder = os.path.join(serv_dir, serv, 'data', 'backup')
        if not os.path.isdir(folder):
            return None

        files = []
        for name in os.listdir(folder):
            if name.endswith('-restore.txt'):
                continue
            path = os.path.join(folder, name)
            if os.path.isfile(path):
                files.append(path)

        if not files:
            return None

        database_files = [path for path in files if path.endswith('-database.sql')]
        if database_files:
            files = database_files

        return max(files, key=os.path.getmtime)
