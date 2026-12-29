mkdir -p /etc/systemd/system/panel.service.d
printf '[Service]\nRuntimeDirectory=panel\n' > /etc/systemd/system/panel.service.d/override.conf
systemctl daemon-reload; systemctl reset-failed panel; systemctl restart panel
