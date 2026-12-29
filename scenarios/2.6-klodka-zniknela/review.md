## Przyczyna

Link `/etc/ssl/firma/aktualny` wskazywał na `zam-1182`, czyli certyfikat, który już wygasł. Nowy leżał obok, ale nikt go nie podpiął.

## Jak można było do tego dojść

1. `curl -v https://sklep.firma.lan` mówi `certificate has expired`.
2. W konfiguracji nginx jest ścieżka przez `aktualny`, a `ls -l /etc/ssl/firma` pokazuje, dokąd prowadzi link.
3. Porównanie wszystkich certyfikatów:

```
for f in /etc/ssl/firma/zam-*/strona.crt; do
  echo "$f"; openssl x509 -in "$f" -noout -subject -dates
done
```

`zam-1240` jest ważny, ale wystawiony na `poczta.firma.lan`. Pasuje `zam-1251`.

## Rozwiązanie

```
sudo ln -sfn zam-1251 /etc/ssl/firma/aktualny
sudo nginx -t
sudo systemctl reload nginx
```

`-n` jest ważne: bez niego `ln` utworzy nowy link **w środku** katalogu, na który wskazuje stary.

## Co sprawdza przeglądarka

1. **Data:** czy certyfikat jest teraz ważny.
2. **Nazwa:** czy jest na tę domenę.
3. **Podpis:** czy wystawił go ktoś, komu przeglądarka ufa.

Każdy z tych trzech błędów wygląda dla klienta podobnie, a naprawia się je inaczej.

## Co naprawdę pokazuje serwer

Plik na dysku i certyfikat podawany klientom to nie zawsze to samo. Sprawdzisz to z zewnątrz:

```
openssl s_client -connect sklep.firma.lan:443 </dev/null | openssl x509 -noout -dates
```

## Gdzie to spotkasz

Na swoim VPS certyfikat odnawia certbot, a po odnowieniu nginx trzeba przeładować. `sudo certbot renew --dry-run` sprawdza, czy odnowienie zadziała. Data ważności certyfikatu powinna być w monitoringu.
