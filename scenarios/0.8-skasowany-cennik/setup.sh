set -e
d=/var/www/strona; mkdir -p $d/img
echo '<h1>Strona firmy</h1>' > $d/index.html; echo '<h1>Cennik: paleta 129 zl</h1>' > $d/cennik.html
echo '<p>tel. 58 000 00 00</p>' > $d/kontakt.html
echo '<svg id="logo"/>' > $d/img/logo.svg; echo '<svg id="mapa"/>' > $d/img/mapa.svg
chown -R www-data:www-data $d; find $d -exec touch -d '2026-11-03 10:15' {} +
tar -czf /var/backups/strona.tar.gz -C / var/www/strona; chmod 600 /var/backups/strona.tar.gz
rm -r $d/img $d/cennik.html; echo '<p>tel. 58 111 22 33</p>' > $d/kontakt.html
old=$(date -d '-1 days 13:17' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
