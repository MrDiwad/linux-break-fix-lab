set -e
useradd -r -d /opt/sklep -s /usr/sbin/nologin sklep
install -d /opt/sklep /etc/sklep
printf '[sklep]\nsocket = /run/sklep/sklep.sock\nsocket_mode = 660\n' > /etc/sklep/sklep.conf
cat > /opt/sklep/app.py <<'X'
"""Sklep internetowy."""
import configparser
import http.server
import os
import socketserver

config = configparser.ConfigParser()
config.read("/etc/sklep/sklep.conf")
PATH = config.get("sklep", "socket")
MODE = int(config.get("sklep", "socket_mode"), 8)
PAGE = '<!doctype html><meta charset="utf-8"><title>Sklep</title><h1>Sklep otwarty</h1>\n'.encode()


class Server(socketserver.ThreadingMixIn, socketserver.UnixStreamServer):
    daemon_threads = True


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)

    def log_message(self, fmt, *args):
        print("sklep:", fmt % args, flush=True)


if os.path.exists(PATH):
    os.unlink(PATH)
server = Server(PATH, Handler)
os.chmod(PATH, MODE)
print(f"sklep: gotowy, {PATH}", flush=True)
server.serve_forever()
X
cat > /etc/systemd/system/sklep.service <<'X'
[Unit]
Description=Sklep internetowy
After=network.target

[Service]
User=sklep
Group=sklep
RuntimeDirectory=sklep
RuntimeDirectoryMode=0750
ExecStart=/usr/bin/python3 /opt/sklep/app.py
Restart=on-failure

[Install]
WantedBy=multi-user.target
X
cat > /etc/nginx/sites-available/sklep <<'X'
server {
    listen 80 default_server;
    server_name _;

    location / {
        proxy_pass http://unix:/run/sklep/sklep.sock;
        proxy_set_header Host $host;
    }
}
X
rm /etc/nginx/sites-enabled/default; ln -s /etc/nginx/sites-available/sklep /etc/nginx/sites-enabled/sklep
systemctl enable sklep nginx
old=$(date -d '-1 days 13:18' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
