systemctl stop oferta; mv /etc/systemd/system/oferta.service /root/; systemctl daemon-reload; systemctl mask oferta; systemctl restart cennik
