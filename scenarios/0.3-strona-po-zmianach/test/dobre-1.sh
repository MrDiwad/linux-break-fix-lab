sed -i 's|/kontakt.html =404$|/kontakt.html =404;|' /etc/nginx/sites-available/firma; systemctl start nginx
