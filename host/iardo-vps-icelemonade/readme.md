# iardo-vps-icelemonade

## Calagopus

### Backup

- `backup.py --host` hands the host name to `serv/calagopus-wings/task/data-backup.sh`, which reads it from here.
- `calagopus-wings/backup-exclude.txt` skips the files of the installed games that are downloaded again on install.
- It archives every installed game, also the stopped ones, so add each new game's downloadable files to the exclude list.

### Games

- The eggs come from [srv-game](https://github.com/Iardo/srv-game), a personal repo of game server eggs.
- Only one game server runs at a time, stop the current one before starting another.
  - Calagopus does not stop a second one from starting, a low memory kill can hit either of them.
- Open in the firewall only the ports of the game that is running.
- Stopped games still use disk.
