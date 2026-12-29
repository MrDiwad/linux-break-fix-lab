say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

for _ in $(seq 6); do page=$(curl -s -m 2 http://localhost:8040/) && break; sleep 1; done
grep -q 'Cennik 2027' <<<"$page"; say $? 'http://localhost:8040 pokazuje cennik 2027'
systemctl is-active -q cennik; say $? 'Usługa cennik działa'
exit 0
