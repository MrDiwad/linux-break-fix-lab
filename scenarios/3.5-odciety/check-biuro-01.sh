say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
bad=0; for p in 22 222 7777; do nc -z -w 2 app-02 "$p" 2>/dev/null && bad=1; done; say $bad 'Nieużywane porty są zamknięte w firewallu'
r=1; for _ in $(seq 4); do [ "$(runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=2 -p 2222 app-02 hostname 2>/dev/null)" = app-02 ] && r=0 && break; sleep 0.5; done; say $r 'Z biura działa SSH na porcie 2222'
r=1; for _ in $(seq 5); do curl -s -m 2 http://app-02:80/ | grep -q 'Bursztyn' && r=0 && break; sleep 0.5; done; say $r 'Z biura działa strona'
exit 0
