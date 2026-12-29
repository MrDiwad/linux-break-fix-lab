set -e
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
mkdir -p /opt/panel
cat > /opt/panel/app.py <<'X'
import http.server

PAGE = "Panel administracyjny\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


http.server.ThreadingHTTPServer(("0.0.0.0", 9090), Handler).serve_forever()
X
cat > /etc/systemd/system/panel.service <<'X'
[Unit]
Description=Panel administracyjny
After=network.target

[Service]
User=www-data
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/bin/python3 /opt/panel/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
systemctl enable panel
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 9090/tcp
sed -i 's/^ENABLED=no/ENABLED=yes/' /etc/ufw/ufw.conf
old=$(date -d '-33 days 13:8' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
