say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

f=/srv/kopie/faktury-$(date +%F).tar.gz; rm -f "$f"
timeout 60 systemctl start kopia >/dev/null 2>&1
for _ in $(seq 10); do case "$(systemctl show -p ActiveState --value kopia.service)" in active|activating) sleep 0.5;; *) break;; esac; done
d=$(mktemp -d); tar -xzf "$f" -C "$d" 2>/dev/null
x=$(find "$d" -type d -name faktury | head -1); [ -n "$x" ] && diff -r "$x" /srv/faktury >/dev/null 2>&1; say $? 'Usługa kopia tworzy dzisiejszą kopię ze wszystkimi fakturami'
rm -rf "$d"
[ -e "$f" ] && [ "$(ls /srv/kopie | grep -c '^faktury-.*\.tar\.gz$')" = 7 ] && [ -e /srv/kopie/faktury-2026-11-09.tar.gz ] && [ ! -e /srv/kopie/faktury-2026-11-01.tar.gz ]; say $? 'Zostaje 7 najnowszych kopii'
[ -e "$f" ] && ! runuser -u nobody -- test -r "$f"; say $? 'Kopię może czytać tylko root'
systemctl is-enabled -q kopia.timer 2>/dev/null && systemctl is-active -q kopia.timer && systemctl show -p TimersCalendar --value kopia.timer | grep -q '03:00:00'; say $? 'Timer jest włączony i ustawiony na 3:00'
[ "$(systemctl show -p Persistent --value kopia.timer 2>/dev/null)" = yes ]; say $? 'Pominięta kopia zrobi się po włączeniu serwera'
exit 0
