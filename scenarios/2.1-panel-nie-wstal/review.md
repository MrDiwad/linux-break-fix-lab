## Przyczyna

Panel przy starcie zapisuje swój numer procesu w `/run/panel/panel.pid`. Katalog `/run` leży w pamięci RAM i po restarcie jest pusty. Ktoś kiedyś utworzył `/run/panel` ręcznie i przez miesiące wszystko działało, aż do pierwszego restartu.

## Jak można było do tego dojść

1. `systemctl status panel` pokazuje stan `failed` i kilka nieudanych prób startu. Usługa jest włączona (`enabled`), więc systemd próbował.
2. `journalctl -u panel` podaje powód: `cannot write pid file`, `No such file or directory` i pełną ścieżkę.
3. `ls -ld /run/panel` potwierdza, że nie ma całego katalogu, a nie tylko pliku.
4. `findmnt /run` mówi, że to `tmpfs`, czyli system plików w pamięci. To łączy objaw z restartem.

## Rozwiązanie

Niech katalog tworzy systemd przy każdym starcie usługi. Komenda `sudo systemctl edit panel` otwiera plik z nadpisaniami, do którego dopisujesz:

```
[Service]
RuntimeDirectory=panel
```

Potem `sudo systemctl restart panel`. Katalog powstaje przed startem programu i od razu należy do użytkownika `panel`.

## Inne poprawne drogi

- **tmpfiles.d:** plik `/etc/tmpfiles.d/panel.conf` z linią `d /run/panel 0755 panel panel -`. Dobre, gdy z katalogu korzysta kilka usług.
- **Zmiana ścieżki** `pid_file` w `/etc/panel/panel.conf` na trwały katalog należący do `panel`. Działa, ale stary plik z numerem procesu przetrwa restart i może wprowadzać w błąd.

Samo `mkdir /run/panel` naprawia panel tylko do następnego restartu.

## Gdzie to spotkasz

- W programach instalowanych ręcznie, poza pakietem. Pakiety z dystrybucji zwykle mają już `RuntimeDirectory` albo plik w `/usr/lib/tmpfiles.d`.
- W kontenerach, gdzie `/run` często też jest pusty przy każdym starcie.
- Wszędzie, gdzie serwer nie był restartowany od miesięcy. Dlatego planowe restarty są dobrym testem.
