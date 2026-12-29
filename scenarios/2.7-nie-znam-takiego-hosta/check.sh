say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

for _ in $(seq 6); do curl -s -m 2 http://localhost/ >/dev/null && break; sleep 1; done
su - dawid -c aktualizuj 2>/dev/null | grep -q 'wersja 4.2'; say $? 'aktualizuj kończy się bez błędu'
getent hosts repo.firma.lan >/dev/null; say $? 'Programy na serwerze znają nazwę repo.firma.lan'
! grep -v '^[[:space:]]*#' /etc/hosts | grep -q 'repo.firma.lan' && grep -q 'repo.firma.lan' /usr/local/bin/aktualizuj; say $? 'Adres nie jest wpisany na sztywno'
exit 0
