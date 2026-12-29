set -e
useradd -m -s /bin/bash stazysta; useradd -r -d /opt/faktury -s /usr/sbin/nologin faktury
cat > /home/stazysta/symulacja.py <<'X'
import signal

signal.signal(signal.SIGTERM, signal.SIG_IGN)
signal.signal(signal.SIGHUP, signal.SIG_IGN)
signal.signal(signal.SIGINT, signal.SIG_IGN)
x = 1
while True:
    x = (x * 1103515245 + 12345) % 2147483648
X
chown stazysta:stazysta /home/stazysta/symulacja.py
mkdir -p /opt/faktury
printf 'import time\n\nwhile True:\n    time.sleep(5)\n' > /opt/faktury/wysylka.py
printf '[Unit]\nDescription=Wysylka faktur\n\n[Service]\nUser=faktury\nExecStart=/usr/bin/python3 /opt/faktury/wysylka.py\n\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/faktury.service
systemctl enable faktury
old=$(date -d '-2 days 13:55' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
