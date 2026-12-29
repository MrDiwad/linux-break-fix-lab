set -e
useradd -r -d /opt/formularz -s /usr/sbin/nologin formularz
mkdir -p /opt/formularz; install -d -o formularz -g formularz -m 755 /var/lib/formularz
cat > /opt/formularz/app.py <<'X'
import http.server
import sys

FILE = "/var/lib/formularz/zgloszenia.csv"


class Handler(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        text = self.rfile.read(int(self.headers.get("Content-Length", 0))).decode(errors="replace")
        try:
            with open(FILE, "a", encoding="utf-8") as f:
                f.write(text.replace("\n", " ") + "\n")
            code, msg = 201, "przyjeto\n"
        except OSError as e:
            print(f"formularz: {e}", file=sys.stderr, flush=True)
            code, msg = 500, "blad serwera\n"
        self.send_response(code)
        self.send_header("Content-Length", str(len(msg)))
        self.end_headers()
        self.wfile.write(msg.encode())

    def log_message(self, *args):
        pass


http.server.ThreadingHTTPServer(("", 8060), Handler).serve_forever()
X
cat > /etc/systemd/system/formularz.service <<'X'
[Unit]
Description=Formularz kontaktowy
After=network.target

[Service]
User=formularz
ExecStart=/usr/bin/python3 /opt/formularz/app.py

[Install]
WantedBy=multi-user.target
X
printf 'Lis;reklamacja 1187\nWrona;pytanie o fakture\n' > /var/lib/formularz/zgloszenia.csv
chmod 600 /var/lib/formularz/zgloszenia.csv
systemctl enable formularz
old=$(date -d '-1 days 13:41' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
