say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
for p in 7777; do setsid timeout 15 nc -lk "$p" >/dev/null 2>&1 </dev/null & done
sleep 0.4
for _ in $(seq 6); do curl -s -m 2 http://localhost:8000/ | grep -q 'Raport' && break; sleep 1; done
curl -s -m 2 http://localhost:8000/ | grep -q 'Raport'; say $? 'Na serwerze raporty działają'
r=1; for _ in $(seq 3); do nc -z -w 2 biuro-01 22 2>/dev/null && r=0 && break; done; say $r 'Serwer może łączyć się na zewnątrz'
exit 0
