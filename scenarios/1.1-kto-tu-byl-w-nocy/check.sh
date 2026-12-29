say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

val() { sed -n "s/^[[:space:]]*$1[[:space:]]*:[[:space:]]*//p" /home/dawid/raport.txt 2>/dev/null | tail -1 | tr -d ' \r"'; }
[ "$(val ssh_ip)" = 203.0.113.77 ]; say $? 'ssh_ip: odpowiedź się zgadza'
[ "$(val ssh_proby)" = 187 ]; say $? 'ssh_proby: odpowiedź się zgadza'
[ "$(val ssh_konto)" = backup ]; say $? 'ssh_konto: odpowiedź się zgadza'
[ "$(val www_404)" = /wp-login.php ]; say $? 'www_404: odpowiedź się zgadza'
[ "$(val www_adresy)" = 38 ]; say $? 'www_adresy: odpowiedź się zgadza'
exit 0
