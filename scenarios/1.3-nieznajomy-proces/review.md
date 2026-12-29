## Jak można było do tego dojść

1. `ps aux | grep zbieracz` daje użytkownika `metryki` i PID. Komenda to samo `python3 zbieracz.py`, bez ścieżki.
2. `sudo lsof -p PID` odpowiada na trzy pytania naraz:
   - `cwd` to katalog pracy, `/usr/local/lib/agent`, więc skrypt to `/usr/local/lib/agent/zbieracz.py`,
   - `TCP ... (LISTEN)` to port 9187,
   - plik otwarty do zapisu to `/var/lib/agent/probki.db`.
3. `systemctl status PID` pokazuje `cron.service`. Proces uruchomił więc cron.
4. `sudo grep -r zbieracz /etc/cron*` wskazuje `/etc/cron.d/sysagent` z wpisem `@reboot`.

## Katalog /proc

To samo znajdziesz bez dodatkowych narzędzi:

```
sudo ls -l /proc/PID/cwd /proc/PID/exe /proc/PID/fd
sudo cat /proc/PID/environ | tr '\0' '\n'
```

`lsof` i `ps` czytają właśnie stamtąd.

## Gdzie szukać autostartu

- usługi i timery: `systemctl list-unit-files --state=enabled`, `systemctl list-timers`,
- cron: `/etc/crontab`, `/etc/cron.d/`, `sudo ls /var/spool/cron/crontabs`.

## Dlaczego nie wyłączać od razu

Nieznany program może być czyimś ważnym narzędziem albo śladem włamania. W obu przypadkach najpierw zbierasz informacje: po zabiciu procesu część z nich znika.

## Gdzie to spotkasz

Na każdym przejętym serwerze i przy każdym alercie bezpieczeństwa.
