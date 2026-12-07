#!/bin/sh
# ActiveSync Logs: at every container start (as root, after Poste.io's own
# start scripts). /data is a volume, so a folder made in the image would be
# hidden on an existing installation: the folder for the rotation settings,
# which the admin (user mail) writes, is made here.
mkdir -p /data/var/activesync-logs
chown mail:mail /data/var/activesync-logs
chmod 0750 /data/var/activesync-logs
# Since 2.5.28 Z-Push runs as its own user and Poste.io's 03-zpush.sh makes
# /data/log/z-push zpush:zpush 0750 at every start: the admin (user mail)
# could no longer read the logs. Its group becomes mail (read and enter only;
# the owner keeps writing). /data/zpush, the device states, is left alone.
# The log files themselves are 0644, as Z-Push writes them.
L=/data/log/z-push
if [ -d "$L" ] && [ ! -L "$L" ]; then
    chgrp mail "$L" && chmod 0750 "$L"
fi
# the rule follows the saved settings also after a new image
/usr/local/bin/activesync-logs-logrotate
