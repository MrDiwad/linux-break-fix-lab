set -e
useradd -M -s /usr/sbin/nologin tkowalska
b=/srv/firma; mkdir -p $b/{biuro/2024,biuro/2025,sklep/conf.d,sklep/log/stare.log,magazyn/.cache,magazyn/log}
for i in 1 2 3 4 5 6 7; do echo "2025-03-0$i start" > $b/sklep/log/dzien-$i.log; done
for i in 1 2 3; do echo "2024-11-0$i ok" > $b/magazyn/log/skaner-$i.log; done
echo ok > $b/magazyn/.cache/index.log; echo ok > $b/sklep/log/stare.log/a.log
echo x > $b/sklep/log/dzien-0.log.gz; echo x > $b/biuro/catalog; echo x > $b/biuro/2024/log.txt
printf 'host = db-01\nport = 5432\n' > $b/sklep/conf.d/baza.conf
printf '# kopia\nhost = db-02\n' > $b/sklep/conf.d/baza.conf.old
printf 'tryb = nocny\nserwer = db-07\n' > $b/magazyn/.cache/sync.ini
echo 'Umowa najmu' > $b/biuro/2025/umowa.txt; chown tkowalska $b/biuro/2025/umowa.txt
head -c 3000000 /dev/urandom > $b/biuro/2024/skany.zip
head -c 7000000 /dev/urandom > $b/magazyn/.cache/obraz.tmp
head -c 1200000 /dev/urandom > $b/sklep/katalog.pdf
printf 'plik_db:\nnajwiekszy:\nile_log:\nwlasciciel:\n' > /home/dawid/raport.txt; chown dawid:dawid /home/dawid/raport.txt
old=$(date -d '-400 days 13:12' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
