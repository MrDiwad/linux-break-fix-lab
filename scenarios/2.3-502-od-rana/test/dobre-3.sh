sed -i 's/660/666/' /etc/sklep/sklep.conf; sed -i 's/Mode=0750/Mode=0755/' /etc/systemd/system/sklep.service
systemctl daemon-reload; systemctl restart sklep
