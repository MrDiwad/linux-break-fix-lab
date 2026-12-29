b() { runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=5 biuro-01 "$@" 2>/dev/null; }
sleep 1
curl -s -m 3 http://localhost:8080/ | grep -q otwarty && ! b nc -z -w 2 sklep-02 8080 && b true
