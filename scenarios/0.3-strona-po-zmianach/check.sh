say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

systemctl is-active -q nginx; say $? 'Usługa nginx działa'
curl -s -m 3 http://localhost/ | grep -q 'Firma Bursztyn'; say $? 'http://localhost/ pokazuje stronę główną'
curl -s -m 3 http://localhost/kontakt | grep -q 'Kontakt: 58'; say $? 'http://localhost/kontakt pokazuje podstronę'
exit 0
