set -e
useradd -r -d /opt/kurier -s /usr/sbin/nologin kurier
install -d /opt/kurier; install -d -o kurier -g kurier /srv/kurier
printf 'KR-1042;Gdynia\nKR-1043;Opole\nKR-1047;Lublin\n' > /srv/kurier/przesylki.csv
chown kurier:kurier /srv/kurier/przesylki.csv; chmod 640 /srv/kurier/przesylki.csv
cat > /opt/kurier/README <<'X'
Jak uruchomic (Tomek)

  cd /opt/kurier
  export KURIER_DANE=/srv/kurier
  python3 kurier.py

Nasluchuje na porcie 8090. Program musi startowac z /opt/kurier,
bo stamtad czyta szablon.html. Okna nie zamykac!
X
printf '<!doctype html><meta charset="utf-8"><title>Kurier</title><h1>Kurier</h1><p>Przesyłki: %%s</p>\n' > /opt/kurier/szablon.html
cat > /opt/kurier/kurier.py <<'X'
"""Lista przesylek dla magazynu."""
import http.server
import os
import sys

DATA = os.environ.get("KURIER_DANE")
if not DATA:
    sys.exit("kurier: brak zmiennej KURIER_DANE")
with open("szablon.html", encoding="utf-8") as f:
    TEMPLATE = f.read()
with open(os.path.join(DATA, "przesylki.csv"), "r+", encoding="utf-8") as f:
    f.read()


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        with open(os.path.join(DATA, "przesylki.csv"), encoding="utf-8") as f:
            ids = [line.split(";")[0] for line in f if line.strip()]
        body = (TEMPLATE % ", ".join(ids)).encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


print("kurier: start na porcie 8090", flush=True)
http.server.ThreadingHTTPServer(("", 8090), Handler).serve_forever()
X
old=$(date -d '-96 days 13:31' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
