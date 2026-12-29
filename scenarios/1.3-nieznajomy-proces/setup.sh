set -e
useradd -r -d /nonexistent -s /usr/sbin/nologin metryki
mkdir -p /usr/local/lib/agent; install -d -o metryki -g metryki /var/lib/agent
cat > /usr/local/lib/agent/zbieracz.py <<'X'
import http.server
import json
import os
import threading
import time

base = json.load(open("/etc/agent.json"))
out = open(os.path.join(base["katalog"], base["nazwa"]), "a", buffering=1)


def collect():
    while True:
        out.write(f"{int(time.time())} {os.getloadavg()[0]}\n")
        time.sleep(30)


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(204)
        self.end_headers()

    def log_message(self, *args):
        pass


threading.Thread(target=collect, daemon=True).start()
http.server.ThreadingHTTPServer(("127.0.0.1", base["port"]), Handler).serve_forever()
X
echo '{"katalog": "/var/lib/agent", "nazwa": "probki.db", "port": 9187}' > /etc/agent.json
printf 'SHELL=/bin/sh\n@reboot metryki cd /usr/local/lib/agent && exec python3 zbieracz.py\n' > /etc/cron.d/sysagent
printf '17 5 * * * root /usr/bin/find /tmp -type f -mtime +30 -delete\n' > /etc/cron.d/porzadki
systemctl enable cron
printf 'uzytkownik:\nplik:\nstart:\nport:\ndane:\n' > /home/dawid/raport.txt; chown dawid:dawid /home/dawid/raport.txt
old=$(date -d '-210 days 13:36' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
