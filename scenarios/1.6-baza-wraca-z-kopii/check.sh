say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

export PGPASSWORD=$(sed -n 's/^DB_PASSWORD=//p' /etc/sklep/db.env) PGCONNECT_TIMEOUT=3; cd /
q() { psql -h 127.0.0.1 -U sklep -d sklep -Atc "$1" 2>/dev/null; }
for _ in $(seq 8); do pg_isready -q -h 127.0.0.1 && break; sleep 1; done
[ "$(q 'select 1')" = 1 ]; say $? 'Sklep łączy się danymi z /etc/sklep/db.env'
[ "$(q 'select (select count(*) from klienci), (select count(*) from zamowienia), (select count(*) from pozycje)')" = '118|443|1302' ]; say $? 'Liczby wierszy zgadzają się z najnowszą kompletną kopią'
q "begin; insert into klienci (nazwa, miasto) values ('proba', 'proba'); update zamowienia set kwota = kwota + 1 where id = 1; delete from pozycje where id = 1; rollback; select 'gotowe'" | grep -q gotowe; say $? 'Sklep może dodawać i zmieniać dane'
systemctl is-enabled -q postgresql; say $? 'PostgreSQL startuje razem z serwerem'
exit 0
