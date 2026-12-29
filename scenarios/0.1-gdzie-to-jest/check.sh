say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

val() { sed -n "s/^[[:space:]]*$1[[:space:]]*:[[:space:]]*//p" /home/dawid/raport.txt 2>/dev/null | tail -1 | tr -d ' \r"'; }
[ "$(val plik_db)" = /srv/firma/magazyn/.cache/sync.ini ]; say $? 'plik_db: odpowiedź się zgadza'
[ "$(val najwiekszy)" = /srv/firma/magazyn/.cache/obraz.tmp ]; say $? 'najwiekszy: odpowiedź się zgadza'
[ "$(val ile_log)" = 12 ]; say $? 'ile_log: odpowiedź się zgadza'
[ "$(val wlasciciel)" = tkowalska ]; say $? 'wlasciciel: odpowiedź się zgadza'
exit 0
