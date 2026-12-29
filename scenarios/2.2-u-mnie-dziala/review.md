## Przyczyna

Usługa nasłuchiwała na `127.0.0.1`, czyli na interfejsie, który istnieje tylko wewnątrz maszyny. Dlatego `curl localhost` działał, a połączenie z sieci trafiało w pustkę.

## Jak można było do tego dojść

1. `curl http://localhost:8000` działa, a `curl http://ADRES_IP:8000` daje „Connection refused”. Objaw jest odtworzony bez Magdy.
2. `sudo ss -tlnp` pokazuje `127.0.0.1:8000`. Usługa dostępna z sieci miałaby `0.0.0.0:8000` albo `*:8000`.
3. `systemctl cat magazyn` prowadzi do `/etc/default/magazyn`, a tam jest `--host 127.0.0.1`.

## Rozwiązanie

W `/etc/default/magazyn` zmień adres na `0.0.0.0`, a potem `sudo systemctl restart magazyn`. Sam plik nic nie zmieni, dopóki usługa go nie przeczyta ponownie.

## Inne poprawne drogi

- Nadpisanie `ExecStart` przez `sudo systemctl edit magazyn`.
- Nginx jako reverse proxy przed aplikacją, a aplikacja zostaje na `127.0.0.1`. W internecie to zwykle najlepszy wybór.

## Co mówi sam błąd

- **Connection refused:** maszyna odpowiada, ale nikt nie słucha na tym adresie i porcie.
- **Timeout:** pakiety giną po drodze, częściej winny jest firewall albo routing.

To rozróżnienie oszczędza mnóstwo czasu.

## Gdzie to spotkasz

W Dockerze niemal na pewno: aplikacja w kontenerze słucha na `127.0.0.1` i mimo `-p 8000:8000` nie odpowiada. Odwrotnie bywa z bazami danych, które celowo zostawia się na `127.0.0.1`.
