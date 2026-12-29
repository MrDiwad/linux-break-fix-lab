sed -i '/try_files .kontakt/d' /etc/nginx/sites-available/firma; mv /var/www/firma/kontakt.html /root/; systemctl start nginx
