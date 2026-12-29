say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

out=$(curl -s -m 5 -X POST http://localhost:8070/skan); grep -q '^zapisano' <<<"$out"; say $? 'Próbny skan się zapisuje'
f=$(sed -n 's/^zapisano //p' <<<"$out"); [ -n "$f" ] && rm -f "/srv/archiwum/skany/$f"
[ "$(df --output=avail -k /srv/archiwum | tail -1)" -ge 30720 ]; say $? 'Na /srv/archiwum jest co najmniej 30 MB wolnego'
[ "$(grep -la '^%PDF-1.4 klient' /srv/archiwum/skany/*.pdf 2>/dev/null | wc -l)" = 24 ]; say $? 'Wszystkie dotychczasowe skany zostały'
systemctl is-active -q skaner; say $? 'Usługa skaner działa'
exit 0
