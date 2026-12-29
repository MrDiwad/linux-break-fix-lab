## Przyczyna

Stary cennik działał dalej jako usługa `oferta` i zajmował port 8040. Nowa usługa `cennik` nie mogła wystartować.

## Jak można było do tego dojść

1. `systemctl status cennik`: `failed`, a w logu `Address already in use`.
2. `sudo ss -tlnp` pokazuje numer procesu na porcie 8040.
3. `systemctl status NUMER` mówi, że proces należy do usługi `oferta`.

## Rozwiązanie

```
sudo systemctl disable --now oferta
sudo systemctl restart cennik
```

`stop` albo `kill` pomaga tylko do restartu, bo stara usługa jest włączona przy starcie systemu.

## Inne poprawne drogi

Możesz ją zamaskować przez `systemctl mask`, wtedy nikt nie uruchomi jej przez pomyłkę. Plik usługi leży jednak w `/etc/systemd/system`, więc najpierw trzeba go usunąć lub przenieść.

## Gdzie to spotkasz

„Address already in use” zobaczysz przy nginx i Apache na jednym serwerze, a w Dockerze jako „port is already allocated”. Droga jest zawsze ta sama: port, proces, usługa.
