say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
bad=0; for p in 9000; do nc -z -w 2 www-04 "$p" 2>/dev/null && bad=1; done; say $bad 'Z biura nie da się wejść na raporty'
bad=0; for p in 7777; do nc -z -w 2 www-04 "$p" 2>/dev/null && bad=1; done; say $bad 'Pozostałe porty są zablokowane'
r=1; for _ in $(seq 5); do curl -s -m 2 http://www-04:80/ | grep -q 'Bursztyn' && r=0 && break; sleep 0.5; done; say $r 'Z biura działa strona'
r=1; for _ in $(seq 4); do [ "$(runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=2 -p 22 www-04 hostname 2>/dev/null)" = www-04 ] && r=0 && break; sleep 0.5; done; say $r 'Z biura działa SSH'
exit 0
