## Przyczyna

W `/etc/nsswitch.conf` linia `hosts:` miała tylko `files`. System szukał nazw wyłącznie w `/etc/hosts` i w ogóle nie pytał serwera DNS.

## Jak można było do tego dojść

1. `dig repo.firma.lan` zwraca adres. Serwer DNS działa i zna nazwę.
2. `curl` i `ping` mówią, że nie znają hosta, a `getent hosts repo.firma.lan` nic nie zwraca.
3. `dig` pyta DNS bezpośrednio, reszta przez system. Różnica wskazuje na ustawienia tego serwera.
4. `/etc/resolv.conf` jest w porządku, więc zostaje `/etc/nsswitch.conf`.

## Rozwiązanie

```
hosts: files dns
```

Zmiana działa od razu dla nowych programów. Usługi, które działały wcześniej, mogą wymagać restartu.

## Jak system zamienia nazwę na adres

1. `/etc/nsswitch.conf` mówi, gdzie szukać i w jakiej kolejności.
2. `files` to `/etc/hosts`.
3. `dns` to serwery z `/etc/resolv.conf`.

## Dlaczego nie wpis w `/etc/hosts`

Zadziałałby do dnia przeprowadzki. Potem serwer łączyłby się ze starym adresem i nikt by nie pamiętał, że ktoś go tam wpisał.

## Które narzędzie co sprawdza

- `dig`, `host`, `nslookup`: serwer DNS.
- `getent hosts`, `ping`, `curl`: to, co widzą programy.

Porównanie obu wyników od razu mówi, po której stronie szukać.

## Gdzie to spotkasz

Na serwerach z `systemd-resolved`, w kontenerach i przy VPN. Podobny objaw daje zły adres w `/etc/resolv.conf`, ale wtedy nie działa też `dig`.
