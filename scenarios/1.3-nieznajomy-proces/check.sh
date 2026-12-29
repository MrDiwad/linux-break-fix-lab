say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }
val() { sed -n "s/^[[:space:]]*$1[[:space:]]*:[[:space:]]*//p" /home/dawid/raport.txt 2>/dev/null | tail -1 | tr -d ' \r"'; }

[ "$(val uzytkownik)" = metryki ]; say $? 'uzytkownik: odpowiedź się zgadza'
[ "$(val plik)" = /usr/local/lib/agent/zbieracz.py ]; say $? 'plik: odpowiedź się zgadza'
[ "$(val start)" = /etc/cron.d/sysagent ]; say $? 'start: odpowiedź się zgadza'
[ "$(val port)" = 9187 ]; say $? 'port: odpowiedź się zgadza'
[ "$(val dane)" = /var/lib/agent/probki.db ]; say $? 'dane: odpowiedź się zgadza'
pgrep -f '[z]bieracz.py' >/dev/null; say $? 'Program nadal działa'
exit 0
