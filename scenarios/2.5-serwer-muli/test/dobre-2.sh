mkdir -p /etc/systemd/system/galeria.service.d; printf '[Service]\nCPUQuota=20%%\n' > /etc/systemd/system/galeria.service.d/override.conf; systemctl daemon-reload; systemctl restart galeria; sleep 9
