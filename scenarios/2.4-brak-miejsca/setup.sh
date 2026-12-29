set -e
useradd -r -d /opt/skaner -s /usr/sbin/nologin skaner
install -d /opt/skaner /srv/archiwum
cat > /opt/skaner/skaner.py <<'X'
"""Przyjmuje skany i zapisuje je w archiwum."""
import datetime
import http.server
import os

BASE = "/srv/archiwum"
log = open(f"{BASE}/log/skaner.log", "a", buffering=1, encoding="utf-8")


def note(text):
    try:
        log.write(f"{datetime.datetime.now():%F %T} {text}\n")
    except OSError:
        pass


class Handler(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        name = f"{BASE}/skany/skan-{datetime.datetime.now():%Y%m%d-%H%M%S-%f}.pdf"
        try:
            with open(name, "wb") as f:
                f.write(b"%PDF-1.4\n" + b"0" * 300_000)
            code, text = 201, f"zapisano {os.path.basename(name)}\n"
        except OSError as e:
            if os.path.exists(name):
                os.unlink(name)
            code, text = 500, f"blad zapisu: {e.strerror}\n"
        note(text.strip())
        self.send_response(code)
        self.send_header("Content-Length", str(len(text)))
        self.end_headers()
        self.wfile.write(text.encode())

    def log_message(self, *args):
        pass


note("start")
http.server.ThreadingHTTPServer(("", 8070), Handler).serve_forever()
X
cat > /etc/systemd/system/skaner.service <<'X'
[Unit]
Description=Skaner dokumentow
After=network.target

[Service]
User=skaner
ExecStartPre=+/usr/bin/install -d -o skaner -g skaner /srv/archiwum/log /srv/archiwum/skany
ExecStart=/usr/bin/python3 /opt/skaner/skaner.py
Restart=always
RestartSec=1

[Install]
WantedBy=multi-user.target
X
systemctl enable skaner
old=$(date -d '-140 days 13:9' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
