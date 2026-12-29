## Pułapka

Najnowsza kopia jest ucięta: `gzip -t` zgłasza `unexpected end of file`. Ma rozmiar i dobrą datę, więc na liście plików wygląda normalnie. Trzeba wziąć poprzednią.

## Rozwiązanie

```
cd /var/backups/sklep
for f in *.sql.gz; do sudo gzip -t "$f" && echo "$f dobry"; done
sudo -u postgres createuser --pwprompt sklep
sudo -u postgres createdb --owner=sklep sklep
zcat sklep-DATA.sql.gz | sudo -u postgres psql -v ON_ERROR_STOP=1 sklep
```

Hasło bierzesz z `/etc/sklep/db.env`.

## Sprawdzenie

Połącz się tak, jak sklep, a nie jako administrator:

```
psql -h 127.0.0.1 -U sklep sklep
SELECT count(*) FROM zamowienia;
```

Porównaj liczby z plikiem `.txt` obok kopii.

## Dlaczego najpierw użytkownik

W kopii są linijki `ALTER TABLE ... OWNER TO sklep`. Gdy takiego użytkownika nie ma, `psql` wypisuje błędy, ale leci dalej, a tabele zostają własnością `postgres`. Dane widać, tylko sklep nie może z nich korzystać.

`ON_ERROR_STOP=1` przerywa przy pierwszym błędzie, zamiast zostawić bazę odtworzoną w połowie.

## Zasady dotyczące kopii

- **Kopia bez próby odtworzenia to nie kopia.** Tu nikt nie zauważył, że ostatnia jest ucięta.
- Skrypt robiący kopię powinien od razu sprawdzać `gzip -t` i zgłaszać błąd.
- 3-2-1: trzy egzemplarze, na dwóch rodzajach nośników, jeden poza firmą.

## Gdzie to spotkasz

W queście Feniks, gdzie odtwarzasz cały serwer na czas. W MySQL i MariaDB robi się to samo przez `mysqldump` i `mysql`.
