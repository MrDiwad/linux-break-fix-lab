printf '[Service]\nType=oneshot\nUMask=0077\nWorkingDirectory=/srv/kopie\nExecStart=/bin/bash -c "tar -czf faktury-$$(date +%%%%F).tar.gz -C /srv faktury && ls -t faktury-* | tail -n +8 | xargs -r rm"\n' > /etc/systemd/system/kopia.service
printf '[Timer]\nOnCalendar=03:00\nPersistent=yes\n[Install]\nWantedBy=timers.target\n' > /etc/systemd/system/kopia.timer
systemctl daemon-reload; systemctl enable --now kopia.timer
