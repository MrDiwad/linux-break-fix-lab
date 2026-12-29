echo 'd /run/panel 0755 panel panel -' > /etc/tmpfiles.d/panel.conf
systemd-tmpfiles --create /etc/tmpfiles.d/panel.conf
systemctl reset-failed panel; systemctl restart panel
