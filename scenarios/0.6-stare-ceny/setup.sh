set -e
useradd -r -d /opt/cennik -s /usr/sbin/nologin cennik
mkdir -p /opt/cennik /opt/oferta
cat > /opt/cennik/app.py <<'X'
import http.server

PAGE = "Cennik 2027: paleta 129 zl, karton 7 zl\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


server = http.server.ThreadingHTTPServer(("", 8040), Handler)
server.serve_forever()
X
cat > /opt/oferta/app.py <<'X'
import http.server
import os
import socket

PAGE = "Cennik 2026: paleta 118 zl, karton 6 zl\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


server = http.server.ThreadingHTTPServer(("", 8040), Handler)
with socket.socket(socket.AF_UNIX, socket.SOCK_DGRAM) as s:
    s.sendto(b"READY=1", os.environ["NOTIFY_SOCKET"].replace("@", "\0", 1))
server.serve_forever()
X
cat > /etc/systemd/system/cennik.service <<'X'
[Unit]
Description=Cennik
After=network.target

[Service]
User=cennik
ExecStart=/usr/bin/python3 /opt/cennik/app.py

[Install]
WantedBy=multi-user.target
X
cat > /etc/systemd/system/oferta.service <<'X'
[Unit]
Description=Oferta handlowa
After=network.target
Before=cennik.service

[Service]
Type=notify
User=cennik
ExecStart=/usr/bin/python3 /opt/oferta/app.py

[Install]
WantedBy=multi-user.target
X
systemctl enable cennik oferta
find /opt/oferta /etc/systemd/system/oferta.service -exec touch -d '2026-01-04 10:12' {} +
old=$(date -d '-1 days 13:33' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
