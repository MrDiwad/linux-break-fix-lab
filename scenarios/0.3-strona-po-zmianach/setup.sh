set -e
mkdir -p /var/www/firma
echo '<!doctype html><title>Firma</title><h1>Firma Bursztyn</h1>' > /var/www/firma/index.html
echo '<!doctype html><title>Kontakt</title><h1>Kontakt: 58 000 00 00</h1>' > /var/www/firma/kontakt.html
cat > /etc/nginx/sites-available/firma <<'X'
server {
    listen 80 default_server;
    server_name _;
    root /var/www/firma;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    location = /kontakt {
        default_type text/html;
        try_files /kontakt.html =404
    }
}
X
rm /etc/nginx/sites-enabled/default; ln -s /etc/nginx/sites-available/firma /etc/nginx/sites-enabled/firma
systemctl enable nginx
old=$(date -d '-1 days 13:26' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
