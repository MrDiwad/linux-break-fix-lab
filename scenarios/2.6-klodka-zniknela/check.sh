say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

for _ in $(seq 6); do curl -sk -m 3 https://sklep.firma.lan/ >/dev/null && break; sleep 1; done
curl -s -m 3 https://sklep.firma.lan/ | grep -q 'Sklep otwarty'; say $? 'https://sklep.firma.lan działa bez ostrzeżeń'
c=$(openssl s_client -connect sklep.firma.lan:443 -servername sklep.firma.lan </dev/null 2>/dev/null | openssl x509 2>/dev/null)
openssl x509 -checkend 864000 -noout <<<"$c" >/dev/null 2>&1; say $? 'Serwer pokazuje ważny certyfikat'
openssl x509 -noout -checkhost sklep.firma.lan <<<"$c" 2>/dev/null | grep -q 'does match'; say $? 'Certyfikat jest wystawiony na sklep.firma.lan'
systemctl is-active -q nginx; say $? 'Usługa nginx działa'
exit 0
