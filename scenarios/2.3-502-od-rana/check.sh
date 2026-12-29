say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

for _ in $(seq 6); do page=$(curl -sf -m 2 http://localhost/) && break; sleep 1; done
grep -q 'Sklep otwarty' <<<"$page"; say $? 'http://localhost/ pokazuje sklep'
systemctl is-active -q nginx && systemctl is-active -q sklep; say $? 'Usługi nginx i sklep działają'
pid=$(systemctl show -p MainPID --value sklep)
[ "${pid:-0}" -gt 0 ] && [ "$(ps -o user= -p "$pid" | tr -d ' ')" = sklep ]; say $? 'Aplikacja działa na użytkowniku sklep'
w=$(ps -eo user:20,args | grep '[n]ginx: worker' | awk '{print $1}' | sort -u)
[ "$w" = www-data ]; say $? 'Procesy robocze nginx działają na www-data'
exit 0
