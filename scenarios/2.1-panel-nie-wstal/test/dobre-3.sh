install -d -o panel /var/lib/panel
sed -i 's#/run/panel/#/var/lib/panel/#' /etc/panel/panel.conf
systemctl reset-failed panel; systemctl restart panel
