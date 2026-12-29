set -e
useradd -r -d /opt/galeria -s /usr/sbin/nologin galeria
mkdir -p /opt/galeria /opt/witryna; install -d -o galeria -g galeria /var/lib/galeria
cat > /opt/galeria/praca.py <<'X'
import hashlib
import sys
import time

end = time.process_time() + 0.4
data = sys.argv[1].encode()
while time.process_time() < end:
    data = hashlib.sha256(data).digest()
X
cat > /opt/galeria/harmonogram.py <<'X'
import configparser
import pathlib
import subprocess
import sys
import time

conf = configparser.ConfigParser()
conf.read("/etc/galeria.conf")
pause = conf.getint("miniatury", "co_ile_sekund")
sizes = conf.get("miniatury", "rozmiary").split()
while True:
    jobs = [subprocess.Popen([sys.executable, "/opt/galeria/praca.py", s]) for s in sizes]
    for j in jobs:
        j.wait()
    pathlib.Path("/var/lib/galeria/ostatnio").write_text(f"{time.time():.0f}\n")
    time.sleep(pause)
X
printf '[miniatury]\nrozmiary = 160 320 640 1280\nco_ile_sekund = 0\n' > /etc/galeria.conf
cat > /opt/witryna/app.py <<'X'
import http.server

PAGE = "Galeria firmy\n".encode()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)


http.server.ThreadingHTTPServer(("", 80), Handler).serve_forever()
X
printf '[Unit]\nDescription=Galeria, miniatury\n\n[Service]\nUser=galeria\nExecStart=/usr/bin/python3 /opt/galeria/harmonogram.py\nRestart=always\n\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/galeria.service
printf '[Unit]\nDescription=Strona galerii\n\n[Service]\nUser=www-data\nAmbientCapabilities=CAP_NET_BIND_SERVICE\nExecStart=/usr/bin/python3 /opt/witryna/app.py\nRestart=always\n\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/witryna.service
systemctl enable galeria witryna
old=$(date -d '-1 days 13:49' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
