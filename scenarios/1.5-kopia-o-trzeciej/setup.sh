set -e
mkdir -p /srv/faktury/2026 /srv/kopie
for i in 01 02 03 04 05 06; do echo "FV $i/2026;$((RANDOM + 100))" > /srv/faktury/2026/fv-$i.csv; done
echo 'numeracja: 7' > /srv/faktury/licznik; chmod -R o-rwx /srv/faktury
for i in 1 2 3 4 5 6 7 8 9; do
  f=/srv/kopie/faktury-2026-11-0$i.tar.gz
  tar -czf $f -C /srv faktury; chmod 600 $f; touch -d "2026-11-0$i 16:2$i" $f
done
old=$(date -d '-29 days 13:7' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
