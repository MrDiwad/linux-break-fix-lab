page=
for _ in $(seq 8); do
  page=$(curl -s -m 2 http://localhost:8080/) && break
  sleep 1
done
say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
grep -q 'Panel zamówień' <<<"$page"; say $? 'Panel odpowiada pod http://localhost:8080'
systemctl is-active -q panel; say $? 'Usługa panel działa'
pid=$(systemctl show -p MainPID --value panel)
[ "${pid:-0}" -gt 0 ] && [ "$(ps -o user= -p "$pid" | tr -d ' ')" = panel ]; say $? 'Usługa działa na użytkowniku panel'
exit 0
