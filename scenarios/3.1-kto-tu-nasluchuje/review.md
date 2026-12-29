## Rozwiązanie

1. `sudo ss -tlnp` pokazuje porty 22, 80 i 8080 na `0.0.0.0` oraz 5000 na `127.0.0.1`.
2. `sudo ufw status verbose` pokazuje otwarte 22, 80 i 8443 oraz domyślne `deny (incoming)`.
3. `systemctl status PID` dla procesu z portu 80 wskazuje usługę `witryna`.

| Port | Słucha | Firewall | Z biura |
|---|---|---|---|
| 80 | dla wszystkich | otwarty | działa |
| 8080 | dla wszystkich | zamknięty | timeout |
| 5000 | tylko lokalnie | zamknięty | timeout |
| 8443 | nic | otwarty | connection refused |

## Dwa warunki naraz

Żeby ktoś z zewnątrz się połączył, usługa musi **słuchać na właściwym adresie** i firewall musi **przepuścić port**. Przy każdym problemie z połączeniem sprawdzasz oba.

## Co mówi błąd

- **Timeout:** pakiet zniknął, zwykle przez firewall.
- **Connection refused:** pakiet doszedł, ale nikt nie słucha.

## Gdzie to spotkasz

Na swoim VPS, od razu. Port otwarty, na którym nic nie słucha, to śmieć w konfiguracji: kiedyś coś tam wystartuje i od razu będzie widoczne w internecie.
