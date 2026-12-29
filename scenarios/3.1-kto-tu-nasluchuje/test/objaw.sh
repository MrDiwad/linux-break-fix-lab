b() { runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=5 biuro-01 "$@" 2>/dev/null; }
sleep 1
b curl -s -m 3 http://www-03/ | grep -q Bursztyn && ! b nc -z -w 2 www-03 8080 && curl -s http://localhost:8080 | grep -q Magazyn && ufw status | grep -q 8443
