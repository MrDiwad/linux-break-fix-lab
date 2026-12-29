set -e
mkdir -p /opt/sklep
cat > /opt/sklep/app.py <<'X'
import http.server

PAGE = "Sklep otwarty\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


http.server.ThreadingHTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
X
cat > /etc/systemd/system/sklep.service <<'X'
[Unit]
Description=Sklep
After=network.target

[Service]
User=www-data
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/bin/python3 /opt/sklep/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
systemctl enable sklep
mkdir -p /opt/baza
cat > /opt/baza/app.py <<'X'
import http.server

PAGE = "baza\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


http.server.ThreadingHTTPServer(("0.0.0.0", 3306), Handler).serve_forever()
X
cat > /etc/systemd/system/baza.service <<'X'
[Unit]
Description=Baza
After=network.target

[Service]
User=www-data
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/bin/python3 /opt/baza/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
systemctl enable baza
ufw allow 22/tcp
ufw allow 8080/udp
sed -i 's/^ENABLED=no/ENABLED=yes/' /etc/ufw/ufw.conf
old=$(date -d '-1 days 13:52' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
