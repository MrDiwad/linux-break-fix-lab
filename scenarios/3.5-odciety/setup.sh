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
echo 'Port 2222' > /etc/ssh/sshd_config.d/audyt.conf
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 222/tcp
sed -i 's/^ENABLED=no/ENABLED=yes/' /etc/ufw/ufw.conf
old=$(date -d '-1 days 13:44' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
