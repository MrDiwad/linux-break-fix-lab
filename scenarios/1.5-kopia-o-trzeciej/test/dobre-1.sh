cat > /usr/local/bin/kopia <<'X'
#!/bin/bash
set -e
umask 077
cd /srv/kopie
tar -czf "faktury-$(date +%F).tar.gz" -C /srv faktury
ls -1 faktury-*.tar.gz | sort | head -n -7 | xargs -r rm --
X
chmod +x /usr/local/bin/kopia
printf '[Service]\nType=oneshot\nExecStart=/usr/local/bin/kopia\n' > /etc/systemd/system/kopia.service
printf '[Timer]\nOnCalendar=*-*-* 03:00:00\nPersistent=true\n[Install]\nWantedBy=timers.target\n' > /etc/systemd/system/kopia.timer
systemctl daemon-reload; systemctl enable --now kopia.timer
