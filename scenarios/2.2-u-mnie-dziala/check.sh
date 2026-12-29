say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

ip=$(hostname -I | awk '{print $1}')
for _ in $(seq 6); do curl -s -m 2 http://localhost:8000/ >/dev/null && break; sleep 1; done
curl -s -m 2 "http://$ip:8000/" | grep -q paleta; say $? 'API odpowiada po adresie IP serwera'
curl -s -m 2 http://localhost:8000/ | grep -q paleta; say $? 'API odpowiada po localhost'
systemctl is-active -q magazyn; say $? 'Usługa magazyn działa'
exit 0
