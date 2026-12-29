say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
bad=0; for p in 9090; do nc -z -w 2 panel-02 "$p" 2>/dev/null && bad=1; done; say $bad 'Spoza biura panel jest niedostępny'
r=1; for _ in $(seq 5); do curl -s -m 2 http://panel-02:80/ | grep -q 'Bursztyn' && r=0 && break; sleep 0.5; done; say $r 'Spoza biura działa strona'
exit 0
