say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
bad=0; for p in 3306 7777; do nc -z -w 2 sklep-02 "$p" 2>/dev/null && bad=1; done; say $bad 'Z biura baza i pozostałe porty są zablokowane'
r=1; for _ in $(seq 5); do curl -s -m 2 http://sklep-02:8080/ | grep -q 'Sklep otwarty' && r=0 && break; sleep 0.5; done; say $r 'Z biura działa sklep'
r=1; for _ in $(seq 4); do [ "$(runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=2 -p 22 sklep-02 hostname 2>/dev/null)" = sklep-02 ] && r=0 && break; sleep 0.5; done; say $r 'Z biura działa SSH'
exit 0
