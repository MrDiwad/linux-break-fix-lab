mkdir -p /etc/systemd/system/magazyn.service.d
printf '[Service]\nExecStart=\nExecStart=/usr/bin/python3 /opt/magazyn/api.py --host 0.0.0.0\n' > /etc/systemd/system/magazyn.service.d/override.conf
systemctl daemon-reload; systemctl restart magazyn
