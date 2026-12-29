set -e
mkdir -p /opt/repo
cat > /opt/repo/app.py <<'X'
import http.server


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"wersja 4.2\n")


http.server.ThreadingHTTPServer(("", 80), Handler).serve_forever()
X
printf '[Unit]\nDescription=Repozytorium\n\n[Service]\nUser=www-data\nAmbientCapabilities=CAP_NET_BIND_SERVICE\nExecStart=/usr/bin/python3 /opt/repo/app.py\n\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/repo.service
systemctl enable repo
printf '#!/bin/bash\nset -e\nv=$(curl -sS -m 5 http://repo.firma.lan/)\necho "Pobrano: $v"\n' > /usr/local/bin/aktualizuj; chmod 755 /usr/local/bin/aktualizuj
sed -i 's/^hosts:.*/hosts:          files/' /etc/nsswitch.conf
old=$(date -d '-1 days 13:21' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
