## Rozwiązanie

```
sudo ufw allow from 10.80.64.11 to any port 9090 proto tcp
sudo ufw delete allow 9090/tcp
sudo ufw status numbered
```

Nikt inny nie wejdzie, bo zadziała domyślne `deny (incoming)`.

## Kolejność ma znaczenie

ufw sprawdza reguły od góry i **zatrzymuje się na pierwszej pasującej**. Dlatego:

- samo dodanie reguły dla biura nie wystarcza, bo stare `ALLOW Anywhere` dalej wpuszcza resztę,
- szeroki zakaz ustawiony nad wyjątkiem blokuje także wyjątek.

Regułę wstawisz w wybrane miejsce przez `sudo ufw insert 1 ...`.

## Dlaczego nie cała sieć

`from 10.80.64.0/24` obejmuje adresy od 10.80.64.0 do 10.80.64.255, czyli także `obcy-01`. Pojedynczy adres to `/32` i tak go traktuje ufw, gdy nie podasz maski.

## Gdzie to spotkasz

Przy panelach, bazach i SSH na produkcji. Domowy adres IP często się zmienia, więc w praktyce zamiast adresu używa się VPN albo tunelu: `ssh -L 9090:localhost:9090 serwer`.
