say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

val() { sed -n "s/^[[:space:]]*$1[[:space:]]*:[[:space:]]*//p" /home/dawid/raport.txt 2>/dev/null | tail -1 | tr -d ' \r"'; }
u=$(val usluga_80); [ "${u%.service}" = witryna ]; say $? 'usluga_80: odpowiedź się zgadza'
[ "$(val tylko_lokalny)" = 5000 ]; say $? 'tylko_lokalny: odpowiedź się zgadza'
[ "$(val zablokowany)" = 8080 ]; say $? 'zablokowany: odpowiedź się zgadza'
[ "$(val otwarty_pusty)" = 8443 ]; say $? 'otwarty_pusty: odpowiedź się zgadza'
exit 0
