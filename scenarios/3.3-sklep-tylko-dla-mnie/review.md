## Przyczyna

W firewallu był otwarty port `8080/udp`, a strony WWW używają TCP. Dla firewalla to dwa różne porty.

## Jak można było do tego dojść

1. Na serwerze `curl http://localhost:8080` działa, więc usługa jest zdrowa.
2. Z biura jest timeout, a nie „connection refused”. Pakiety giną, więc podejrzany jest firewall.
3. `sudo ss -tlnp` pokazuje `0.0.0.0:8080`, więc adres nasłuchu jest dobry.
4. `sudo ufw status` pokazuje `8080/udp ALLOW`.

## Rozwiązanie

```
sudo ufw allow 8080/tcp
sudo ufw delete allow 8080/udp
```

Druga komenda nie jest konieczna do działania, ale niepotrzebna reguła tylko myli.

## Inne poprawne drogi

`sudo ufw allow 8080` bez protokołu otwiera TCP i UDP.

## TCP a UDP

- **TCP:** strony, SSH, bazy danych, poczta.
- **UDP:** DNS, część VPN-ów, rozmowy wideo, HTTP/3.

## Dlaczego nie `ufw disable`

Sklep by ruszył, a razem z nim baza stałaby się dostępna dla wszystkich.

## Gdzie to spotkasz

W regułach zapory u dostawcy chmury, gdzie protokół wybiera się z listy. W `docker ps` też zobaczysz `8080/tcp`.
