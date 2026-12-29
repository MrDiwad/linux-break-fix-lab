say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

for _ in $(seq 6); do page=$(curl -s -m 2 http://localhost:8050/) && break; sleep 1; done
grep -q pierogi <<<"$page"; say $? 'http://localhost:8050 pokazuje menu'
systemctl is-active -q kantyna; say $? 'Usługa kantyna działa'
exit 0
