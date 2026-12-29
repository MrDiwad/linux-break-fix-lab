set -e
useradd -r -d /opt/panel -s /usr/sbin/nologin panel
install -d /opt/panel /etc/panel
cat > /etc/panel/panel.conf <<'X'
[panel]
port = 8080
pid_file = /run/panel/panel.pid
X
cat > /opt/panel/panel.py <<'X'
#!/usr/bin/env python3
"""Panel zamówień."""
import configparser
import http.server
import os
import sys

CONFIG = "/etc/panel/panel.conf"
PAGE = """<!doctype html>
<html lang="pl"><meta charset="utf-8"><title>Panel zamówień</title>
<h1>Panel zamówień</h1>
<p>Zamówienia do realizacji: 14</p>
</html>
""".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


def main():
    config = configparser.ConfigParser()
    config.read(CONFIG)
    port = config.getint("panel", "port")
    pid_file = config.get("panel", "pid_file")
    try:
        with open(pid_file, "w") as f:
            f.write(f"{os.getpid()}\n")
    except OSError as e:
        sys.exit(f"panel: cannot write pid file: {e}")
    print(f"panel: listening on port {port}", flush=True)
    http.server.ThreadingHTTPServer(("", port), Handler).serve_forever()


if __name__ == "__main__":
    main()
X
chmod 755 /opt/panel/panel.py
cat > /etc/systemd/system/panel.service <<'X'
[Unit]
Description=Panel zamowien
After=network.target

[Service]
User=panel
Group=panel
ExecStart=/opt/panel/panel.py
Restart=on-failure
RestartSec=1

[Install]
WantedBy=multi-user.target
X
systemctl enable panel
old=$(date -d '-214 days 11:42' '+%F %T')
touch -h -d "$old" /opt/panel/panel.py /opt/panel /etc/panel/panel.conf /etc/panel /etc/systemd/system/panel.service \
  /etc/systemd/system/multi-user.target.wants/panel.service /etc/systemd/system/multi-user.target.wants /etc/systemd/system /opt \
  /etc/passwd /etc/passwd- /etc/shadow /etc/shadow- /etc/group /etc/group- /etc/gshadow /etc/gshadow- /etc/subuid /etc/subgid /etc/subuid- /etc/subgid- 2>/dev/null || true
