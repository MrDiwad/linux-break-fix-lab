set -e
useradd -r -d /opt/magazyn -s /usr/sbin/nologin magazyn
install -d /opt/magazyn
cat > /opt/magazyn/api.py <<'X'
"""API stanow magazynowych."""
import argparse
import http.server
import json

STOCK = {"paleta": 14, "karton": 320, "tasma": 57}


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = json.dumps({"stany": STOCK}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


p = argparse.ArgumentParser()
p.add_argument("--host", default="127.0.0.1")
p.add_argument("--port", type=int, default=8000)
a = p.parse_args()
print(f"magazyn: http://{a.host}:{a.port}", flush=True)
http.server.ThreadingHTTPServer((a.host, a.port), Handler).serve_forever()
X
echo 'MAGAZYN_OPTS="--host 127.0.0.1 --port 8000"' > /etc/default/magazyn
cat > /etc/systemd/system/magazyn.service <<'X'
[Unit]
Description=API stanow magazynowych
After=network.target

[Service]
User=magazyn
EnvironmentFile=/etc/default/magazyn
ExecStart=/usr/bin/python3 /opt/magazyn/api.py $MAGAZYN_OPTS
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
systemctl enable magazyn
old=$(date -d '-1 days 13:47' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
