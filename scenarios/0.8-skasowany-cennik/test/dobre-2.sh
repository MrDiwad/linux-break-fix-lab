mkdir /tmp/k; tar -xzf /var/backups/strona.tar.gz -C /tmp/k; cp -r /tmp/k/var/www/strona/{cennik.html,img} /var/www/strona/; chown -R www-data:www-data /var/www/strona
