## Przyczyna

Kolega skasował ogromny log `/srv/archiwum/log/skaner.log`, ale usługa `skaner` cały czas miała go otwartego. Nazwa zniknęła z katalogu, a dane zostały na dysku do czasu, aż proces zamknie plik.

## Jak można było do tego dojść

1. `df -h /srv/archiwum` pokazuje 100% zajętości.
2. `sudo du -sh /srv/archiwum` pokazuje dużo mniej. Różnica to właśnie trop.
3. `sudo lsof +L1` wypisuje otwarte pliki bez nazwy w katalogu. Jest tam `skaner.log (deleted)`, rozmiar i numer procesu.

## Rozwiązanie

`sudo systemctl restart skaner`. Stary proces zamyka plik, miejsce wraca od razu, a usługa zakłada nowy log.

## Inne poprawne drogi

Gdy usługi nie wolno restartować, plik można opróżnić przez deskryptor otwarty w procesie:

```
sudo truncate -s 0 /proc/PID/fd/NUMER
```

PID i numer deskryptora podaje `lsof`.

## Jak nie dopuścić do powtórki

- Duży log, z którego ktoś korzysta, **opróżniaj**, a nie kasuj: `sudo truncate -s 0 plik`.
- Na stałe ustaw `logrotate` z limitem rozmiaru. Usługa musi po rotacji otworzyć plik od nowa albo rotacja używa `copytruncate`.
- Sprawdź, czemu log urósł. Tu ktoś zostawił komunikaty `DEBUG`.

## Gdzie to spotkasz

To klasyczne pytanie rekrutacyjne i częsty nocny alert. Drugi klasyk z tym samym komunikatem to brak i-węzłów przy wolnym miejscu: `df -i`.
