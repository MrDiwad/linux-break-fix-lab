## Przyczyna

W `/etc/nginx/sites-available/firma` po `try_files /kontakt.html =404` brakowało średnika. Nginx z błędną konfiguracją nie startuje wcale, więc przestała działać cała strona.

Wczoraj nikt tego nie zauważył, bo działający nginx pracował jeszcze na starej konfiguracji. Błąd wyszedł dopiero przy restarcie.

## Jak można było do tego dojść

1. `systemctl status nginx`: usługa jest w stanie `failed`.
2. `sudo nginx -t` podaje `unexpected "}"`, plik i numer linii.
3. Klamra jest w porządku. Nginx czytał dalej, bo poprzednia linia się nie skończyła.

## Rozwiązanie

Dopisz średnik, a potem:

```
sudo nginx -t
sudo systemctl start nginx
```

## Nawyk na zawsze

Po każdej zmianie: najpierw `sudo nginx -t`, a dopiero potem `sudo systemctl reload nginx`. Reload przy błędnej konfiguracji zostawia działającą starą wersję, restart wyłącza stronę.

## Gdzie to spotkasz

Na swoim VPS. Podobne testy mają inne programy: `sudo sshd -t` dla SSH, `visudo -c` dla sudo.
