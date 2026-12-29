say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

f=/var/lib/formularz/zgloszenia.csv
for _ in $(seq 6); do curl -s -m 2 http://localhost:8060/ >/dev/null && break; sleep 1; done
size=$(stat -c %s $f 2>/dev/null || echo 0)
curl -s -m 3 -d 'kontrola' http://localhost:8060/ | grep -q przyjeto && tail -1 $f | grep -q kontrola; say $? 'Nowe zgłoszenie się zapisuje'
[ -f $f ] && truncate -s "$size" $f
grep -q 'reklamacja 1187' $f && grep -q Wrona $f; say $? 'Stare zgłoszenia zostały'
! runuser -u nobody -- test -r $f && ! runuser -u nobody -- test -w $f; say $? 'Inni użytkownicy nie mogą czytać ani zmieniać zgłoszeń'
[ "$(ps -o user= -p "$(systemctl show -p MainPID --value formularz)" 2>/dev/null | tr -d ' ')" = formularz ]; say $? 'Usługa nadal działa na użytkowniku formularz'
exit 0
