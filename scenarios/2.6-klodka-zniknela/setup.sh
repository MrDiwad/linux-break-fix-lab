set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq && apt-get install -y -qq --no-install-recommends openssl ca-certificates >/dev/null && rm -rf /var/lib/apt/lists/*

b=/etc/ssl/firma; w=$(mktemp -d); mkdir -p $b /var/www/sklep
openssl req -x509 -newkey rsa:2048 -nodes -keyout $w/ca.key -out $w/ca.crt -days 3650 -subj '/O=Firma Bursztyn/CN=Firma Bursztyn CA' 2>/dev/null
cp $w/ca.crt /usr/local/share/ca-certificates/firma.crt; update-ca-certificates >/dev/null 2>&1
crt() { # katalog, nazwa, od, do
  mkdir -p $b/$1
  openssl req -newkey rsa:2048 -nodes -keyout $b/$1/strona.key -out $w/r.csr -subj "/CN=$2" 2>/dev/null
  printf 'subjectAltName=DNS:%s\n' "$2" > $w/ext
  openssl x509 -req -in $w/r.csr -CA $w/ca.crt -CAkey $w/ca.key -out $b/$1/strona.crt -extfile $w/ext -not_before "$(date -u -d "$3" +%Y%m%d%H%M%SZ)" -not_after "$(date -u -d "$4" +%Y%m%d%H%M%SZ)" 2>/dev/null
  chmod 600 $b/$1/strona.key; touch -d "$3 11:00" $b/$1/* $b/$1
}
crt zam-1182 sklep.firma.lan '-366 days' '-1 day'
crt zam-1240 poczta.firma.lan '-9 days' '+720 days'
crt zam-1251 sklep.firma.lan '-6 days' '+720 days'
ln -s zam-1182 $b/aktualny; rm -r $w
echo '<h1>Sklep otwarty</h1>' > /var/www/sklep/index.html
cat > /etc/nginx/sites-available/sklep <<'X'
server {
    listen 443 ssl default_server;
    server_name sklep.firma.lan;
    ssl_certificate     /etc/ssl/firma/aktualny/strona.crt;
    ssl_certificate_key /etc/ssl/firma/aktualny/strona.key;
    root /var/www/sklep;
}
X
rm /etc/nginx/sites-enabled/default; ln -s /etc/nginx/sites-available/sklep /etc/nginx/sites-enabled/sklep
nginx -t 2>/dev/null; systemctl enable nginx
old=$(date -d '-5 days 13:40' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
