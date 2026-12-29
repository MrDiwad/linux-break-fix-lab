sed -i 's/^User=.*/User=root/' /etc/systemd/system/formularz.service; systemctl daemon-reload; systemctl restart formularz
