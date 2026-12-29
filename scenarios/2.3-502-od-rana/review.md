## Przyczyna

Nginx i aplikacja rozmawiają przez plik gniazda `/run/sklep/sklep.sock`. Po porządkach katalog i gniazdo należą do `sklep:sklep` i są zamknięte dla innych. Nginx działa na `www-data`, więc dostaje „Permission denied” i zwraca klientowi 502. Obie usługi z osobna były zdrowe.

## Jak można było do tego dojść

1. `systemctl status sklep nginx`: obie działają. Problem leży między nimi.
2. `sudo tail /var/log/nginx/error.log` pokazuje `connect() to unix:/run/sklep/sklep.sock failed (13: Permission denied)`.
3. `sudo namei -l /run/sklep/sklep.sock` wypisuje prawa każdego elementu ścieżki.
4. `id www-data` potwierdza, że nginx nie należy do grupy `sklep`.

Aplikację można sprawdzić z pominięciem nginx: `sudo curl --unix-socket /run/sklep/sklep.sock http://localhost/`.

## Rozwiązanie

```
sudo usermod -aG sklep www-data
sudo systemctl restart nginx
```

Grupy są wczytywane przy starcie procesu, stąd restart nginx.

## Inne poprawne drogi

- `Group=www-data` dla usługi `sklep` przez `sudo systemctl edit sklep`. Gniazdo i katalog dostają wtedy grupę nginx.
- Połączenie po porcie na `127.0.0.1` zamiast gniazda. Mniej kłopotów z prawami, ale port jest dostępny dla każdego procesu na maszynie.

## Dlaczego nie skróty

- `chmod 777` na gnieździe znika przy każdym starcie aplikacji.
- `user root` w nginx otwiera stronę kosztem tego, że włamanie przez nginx daje od razu roota.

## Co mówią błędy w logu nginx

- **13, Permission denied:** prawa do gniazda albo katalogu.
- **2, No such file:** gniazda nie ma, aplikacja nie wstała lub używa innej ścieżki.
- **111, Connection refused:** nikt nie słucha.

## Gdzie to spotkasz

Przy PHP-FPM i Gunicornie za nginx, a także przy `/var/run/docker.sock`, gdy użytkownik nie jest w grupie `docker`.
