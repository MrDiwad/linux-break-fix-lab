## Rozwiązanie

Skrypt `/usr/local/bin/kopia`, z prawem wykonywania:

```
#!/bin/bash
set -e
umask 077
cd /srv/kopie
tar -czf "faktury-$(date +%F).tar.gz" -C /srv faktury
ls -1 faktury-*.tar.gz | sort | head -n -7 | xargs -r rm --
```

Usługa `/etc/systemd/system/kopia.service`:

```
[Unit]
Description=Kopia faktur

[Service]
Type=oneshot
ExecStart=/usr/local/bin/kopia
```

Timer `/etc/systemd/system/kopia.timer`:

```
[Unit]
Description=Kopia faktur codziennie o 3:00

[Timer]
OnCalendar=*-*-* 03:00:00
Persistent=true

[Install]
WantedBy=timers.target
```

Na koniec `sudo systemctl daemon-reload` i `sudo systemctl enable --now kopia.timer`.

## Najważniejsze miejsca

- **`set -e`** przerywa skrypt po błędzie. Bez tego nieudany `tar` nie zatrzymałby kasowania starych kopii.
- **`umask 077`** sprawia, że nowe pliki czyta tylko właściciel.
- **`head -n -7`** wypisuje wszystko oprócz 7 ostatnich. Data w formacie RRRR-MM-DD sortuje się alfabetycznie, dlatego jest taka wygodna.
- **`Persistent=true`** nadrabia uruchomienie pominięte przy wyłączonym serwerze.

## Sprawdzanie timera

`systemctl list-timers` pokazuje następne uruchomienie, a `systemd-analyze calendar '*-*-* 03:00:00'` tłumaczy zapis czasu.

## Timer czy cron

Cron to jedna linijka: `0 3 * * * root /usr/local/bin/kopia`. Nie nadrabia jednak pominiętych uruchomień, a wynik trudniej znaleźć. Przy timerze wystarczy `journalctl -u kopia`.

## Czego tu jeszcze brakuje

Kopia na tym samym serwerze ginie razem z nim. W prawdziwym życiu trzeba ją jeszcze wysłać gdzie indziej i co jakiś czas próbnie odtworzyć.
