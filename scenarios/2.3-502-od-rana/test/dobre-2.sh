mkdir -p /etc/systemd/system/sklep.service.d; printf '[Service]\nGroup=www-data\n' > /etc/systemd/system/sklep.service.d/override.conf
systemctl daemon-reload; systemctl restart sklep
