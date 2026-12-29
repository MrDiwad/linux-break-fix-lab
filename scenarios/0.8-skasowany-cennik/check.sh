say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

d=/var/www/strona
grep -q '129 zl' $d/cennik.html 2>/dev/null; say $? 'cennik.html jest na miejscu'
grep -q logo $d/img/logo.svg 2>/dev/null && grep -q mapa $d/img/mapa.svg 2>/dev/null; say $? 'Katalog img jest na miejscu, z całą zawartością'
grep -q '111 22 33' $d/kontakt.html 2>/dev/null; say $? 'kontakt.html ma nowy numer telefonu'
[ -e $d/cennik.html ] && [ -e $d/img ] && [ -z "$(find $d ! -user www-data)" ]; say $? 'Pliki strony należą do www-data'
exit 0
