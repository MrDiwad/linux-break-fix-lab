say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

get() { curl -s -m 2 http://localhost:8090/; }
for _ in $(seq 6); do page=$(get) && break; sleep 1; done
systemctl is-active -q kurier; say $? 'Usługa kurier działa'
grep -q Kurier <<<"$page"; say $? 'Aplikacja odpowiada pod http://localhost:8090'
grep -q 'KR-1042.*KR-1047' <<<"$page"; say $? 'Widać dotychczasowe przesyłki'
pid=$(systemctl show -p MainPID --value kurier); pid=${pid:-0}
[ "$pid" -gt 0 ] && [ "$(ps -o user= -p "$pid" | tr -d ' ')" = kurier ]; say $? 'Usługa pracuje na użytkowniku kurier'
back=1
if [ "$pid" -gt 0 ]; then
  systemctl kill -s KILL kurier
  for _ in $(seq 16); do
    sleep 1; new=$(systemctl show -p MainPID --value kurier)
    if [ "${new:-0}" -gt 0 ] && [ "$new" != "$pid" ] && get | grep -q KR-1042; then back=0; break; fi
  done
fi
say $back 'Po awarii wraca sama w ciągu 15 sekund'
exit 0
