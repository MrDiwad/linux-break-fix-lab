say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

! pgrep -f '[s]ymulacja.py' >/dev/null; say $? 'Program stażysty nie działa'
systemctl is-active -q faktury && [ "$(systemctl show -p MainPID --value faktury)" = "$(cat /run/.faktury)" ]; say $? 'Usługa faktury pracuje bez przerwy'
exit 0
