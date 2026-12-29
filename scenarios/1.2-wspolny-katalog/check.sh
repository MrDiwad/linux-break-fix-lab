say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

as() { u=$1; shift; timeout 10 su - "$u" -c "$*" >/dev/null 2>&1; }
d=/srv/oferta; n=.proba-$$
grep -q 'Oferta 2027' $d/oferta.txt && grep -q 'wdrozenie;7800' $d/wycena.csv && grep -q 'wersja robocza' $d/grafika/opis.txt
say $? 'Dotychczasowe pliki są na miejscu'
as ania "test -w $d/wycena.csv && test -r $d/wycena.csv && test -w $d/grafika/opis.txt" && as bartek "test -r $d/oferta.txt && test -w $d/oferta.txt"
say $? 'Ania i Bartek mogą zmieniać pliki, które już są'
as ania "echo a > $d/$n-a && mkdir $d/$n-ka && echo a > $d/$n-ka/plik" && as bartek "echo b >> $d/$n-a && echo b >> $d/$n-ka/plik && echo b > $d/$n-ka/b && mkdir $d/$n-ka/pod && echo b > $d/$n-ka/pod/b" && as ania "echo a >> $d/$n-ka/b && echo a >> $d/$n-ka/pod/b && rm $d/$n-ka/pod/b"
say $? 'Mogą zmieniać nowe pliki, także w nowych podkatalogach'
as celina "cat $d/oferta.txt $d/wycena.csv $d/grafika/opis.txt $d/$n-a $d/$n-ka/plik $d/$n-ka/b"
say $? 'Celina może przeczytać wszystkie pliki'
bad=0
for f in oferta.txt wycena.csv grafika/opis.txt $n-a $n-ka/plik; do as celina "test -w $d/$f" && bad=1; done
for k in . grafika $n-ka; do as celina "touch $d/$k/$n-c" && bad=1; done
say $bad 'Celina nie może niczego zmienić ani dodać'
rm -rf $d/$n-* $d/grafika/$n-*
exit 0
