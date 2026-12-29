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
mkdir -p /opt/magazyn
cat > /opt/magazyn/app.py <<'X'
import http.server

PAGE = "Magazyn\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


http.server.ThreadingHTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
X
cat > /etc/systemd/system/magazyn.service <<'X'
[Unit]
Description=Stany magazynowe
After=network.target

[Service]
User=www-data
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/bin/python3 /opt/magazyn/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
systemctl enable magazyn
mkdir -p /opt/kadry
cat > /opt/kadry/app.py <<'X'
import http.server

PAGE = "Kadry\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


http.server.ThreadingHTTPServer(("127.0.0.1", 5000), Handler).serve_forever()
X
cat > /etc/systemd/system/kadry.service <<'X'
[Unit]
Description=Kadry
After=network.target

[Service]
User=www-data
AmbientCapabilities=CAP_NET_BIND_SERVICE
ExecStart=/usr/bin/python3 /opt/kadry/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
systemctl enable kadry
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 8443/tcp
sed -i 's/^ENABLED=no/ENABLED=yes/' /etc/ufw/ufw.conf
printf 'usluga_80:\ntylko_lokalny:\nzablokowany:\notwarty_pusty:\n' > /home/dawid/raport.txt; chown dawid:dawid /home/dawid/raport.txt
old=$(date -d '-90 days 13:22' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
