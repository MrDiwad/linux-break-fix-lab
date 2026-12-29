Cześć, przejmujemy `www-03` i chcemy wiedzieć, co na nim słucha i co przepuszcza firewall. Niczego nie zmieniaj, tylko sprawdź.

Kuba, zespół infrastruktury

## Co wiemy

- Firewall na tym serwerze to ufw.
- Drugi komputer w tej sieci to `biuro-01`. Z serwera wejdziesz na niego przez `ssh biuro-01`, a wrócisz przez `exit`. Stamtąd sprawdzisz, co widać z zewnątrz.
- W wyniku `ss` pomiń `127.0.0.11`. To wewnętrzny DNS maszyny ćwiczeniowej.

## Kiedy skończone

W pliku `/home/dawid/raport.txt` dopisz odpowiedzi po dwukropku:

- `usluga_80`: jak nazywa się usługa systemd na porcie 80
- `tylko_lokalny`: port, na którym usługa słucha tylko dla samego serwera
- `zablokowany`: port, na którym usługa słucha dla wszystkich, ale zatrzymuje ją firewall
- `otwarty_pusty`: port otwarty w firewallu, na którym nic nie słucha
