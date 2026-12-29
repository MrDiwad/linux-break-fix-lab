set -e
cat > /home/dawid/raport.txt <<'X'
ssh_ip:
ssh_proby:
ssh_konto:
www_404:
www_adresy:
X
chown dawid:dawid /home/dawid/raport.txt
old=$(date -d '-1 days 13:20' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
