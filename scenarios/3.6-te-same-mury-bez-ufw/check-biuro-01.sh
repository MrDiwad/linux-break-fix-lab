say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
bad=0; for p in 8000 7777; do nc -z -w 2 www-05 "$p" 2>/dev/null && bad=1; done; say $bad 'Z biura raporty i pozostałe porty są zablokowane'
r=1; for _ in $(seq 5); do curl -s -m 2 http://www-05:80/ | grep -q 'Bursztyn' && r=0 && break; sleep 0.5; done; say $r 'Z biura działa strona'
r=1; for _ in $(seq 4); do [ "$(runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=2 -p 22 www-05 hostname 2>/dev/null)" = www-05 ] && r=0 && break; sleep 0.5; done; say $r 'Z biura działa SSH'
exit 0
