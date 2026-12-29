say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
for p in 7777; do setsid timeout 15 nc -lk "$p" >/dev/null 2>&1 </dev/null & done
sleep 0.4
for _ in $(seq 6); do curl -s -m 2 http://localhost:9000/ | grep -q 'Raport' && break; sleep 1; done
curl -s -m 2 http://localhost:9000/ | grep -q 'Raport'; say $? 'Na serwerze raporty działają'
