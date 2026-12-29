## Rozwiązanie

```
sudo iptables -A INPUT -i lo -j ACCEPT
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 80 -j ACCEPT
sudo iptables -P INPUT DROP
sudo netfilter-persistent save
```

## Po co każda linijka

- **`-i lo`:** programy na serwerze rozmawiają ze sobą przez loopback. Bez tego `localhost` przestaje działać.
- **`ESTABLISHED,RELATED`:** gdy serwer sam się z czymś łączy, odpowiedź przychodzi przez `INPUT`. Bez tej reguły pytanie wychodzi, a odpowiedź ginie. Nie działa wtedy także `apt` ani DNS.
- **`--dport 22` i `--dport 80`:** nowe połączenia z zewnątrz.
- **`-P INPUT DROP`:** wszystko, co nie pasuje do żadnej reguły, znika. Na końcu, żeby się nie odciąć.
- **`save`:** reguły są w pamięci jądra i restart je kasuje.

## Jak czytać regułę

`-A INPUT` dopisz na koniec łańcucha, `-p tcp --dport 22` warunek, `-j ACCEPT` co zrobić. `-I` wstawia na początek, `-D` usuwa. Licznik pakietów w `iptables -L -v` pokaże, czy reguła w ogóle w coś trafia.

## Trzy łańcuchy

- `INPUT`: ruch do serwera.
- `OUTPUT`: ruch z serwera.
- `FORWARD`: ruch przechodzący przez serwer, czyli routing i Docker.

## Inne poprawne drogi

Zamiast polityki `DROP` możesz dać regułę `-j DROP` na końcu. Nowszym następcą jest `nftables`. Na serwerze z IPv6 potrzebne są jeszcze osobne reguły w `ip6tables`, łatwo o tym zapomnieć.

## Gdzie to spotkasz

ufw i Docker same wpisują reguły do iptables. Obejrzyj na VPS `sudo iptables -S`. W pliku z zapisem możesz tu zobaczyć też reguły `DOCKER_OUTPUT`: to DNS maszyny ćwiczeniowej, pomiń je.
