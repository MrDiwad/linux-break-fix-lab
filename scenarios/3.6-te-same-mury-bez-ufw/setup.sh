set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq && apt-get install -y -qq --no-install-recommends iptables-persistent && rm -rf /var/lib/apt/lists/*
rm -f /etc/iptables/rules.v4 /etc/iptables/rules.v6
systemctl enable netfilter-persistent
mkdir -p /opt/witryna
cat > /opt/witryna/app.py <<'X'
import http.server

PAGE = "Firma Bursztyn\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


http.server.ThreadingHTTPServer(("0.0.0.0", 80), Handler).serve_forever()
X
cat > /etc/systemd/system/witryna.service <<'X'
[Unit]
Description=Strona firmy
After=network.target

[Service]
User=www-data
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/bin/python3 /opt/witryna/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
systemctl enable witryna
mkdir -p /opt/raporty
cat > /opt/raporty/app.py <<'X'
import http.server

PAGE = "Raport miesieczny\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


http.server.ThreadingHTTPServer(("0.0.0.0", 8000), Handler).serve_forever()
X
cat > /etc/systemd/system/raporty.service <<'X'
[Unit]
Description=Raporty
After=network.target

[Service]
User=www-data
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/bin/python3 /opt/raporty/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
systemctl enable raporty
old=$(date -d '-6 days 13:27' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
