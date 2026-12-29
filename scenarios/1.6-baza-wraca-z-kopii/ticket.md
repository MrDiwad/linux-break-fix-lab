Stary serwer bazy umarł razem z dyskiem. Mamy nowy, `baza-01`, z pustym PostgreSQL, i nocne kopie bazy sklepu. Sklep stoi, więc im szybciej, tym lepiej, ale dane muszą być kompletne.

Paweł, sklep internetowy

## Co wiemy

- Kopie są w `/var/backups/sklep`. Obok każdej leży plik `.txt` z liczbą wierszy w chwili robienia kopii.
- Sklep łączy się z `127.0.0.1` do bazy `sklep`. Użytkownika i hasło ma zapisane w `/etc/sklep/db.env`.
- Administratorem bazy jest użytkownik systemowy `postgres`: `sudo -u postgres psql`.

## Kiedy skończone

- Sklep może się połączyć danymi z `/etc/sklep/db.env`.
- Baza pochodzi z najnowszej kopii, która jest kompletna, a liczby wierszy się zgadzają.
- Sklep może dodawać i zmieniać dane.
- Po restarcie serwera nadal tak jest.
