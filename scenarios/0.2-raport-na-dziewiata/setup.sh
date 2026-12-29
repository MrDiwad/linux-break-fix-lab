set -e
printf 'ZA-201;430\nZA-202;610\nZA-203;200\n' > /srv/zamowienia.csv
cat > /usr/local/bin/raport-dnia <<'X'
#!/bin/bash
awk -F';' '{n++; s+=$2} END {print "Zamówienia: " n ", suma: " s " zł"}' /srv/zamowienia.csv
X
chmod 644 /usr/local/bin/raport-dnia /srv/zamowienia.csv
old=$(date -d '-1 days 13:38' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
