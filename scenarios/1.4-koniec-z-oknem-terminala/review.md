## Rozwiązanie

Plik `/etc/systemd/system/kurier.service`:

```
[Unit]
Description=Lista przesyłek
After=network.target

[Service]
User=kurier
WorkingDirectory=/opt/kurier
Environment=KURIER_DANE=/srv/kurier
ExecStart=/usr/bin/python3 kurier.py
Restart=on-failure
RestartSec=2

[Install]
WantedBy=multi-user.target
```

Potem dwie komendy:

```
sudo systemctl daemon-reload
sudo systemctl enable --now kurier
```

## Skąd wzięła się każda linijka

- `cd /opt/kurier` to `WorkingDirectory`.
- `export KURIER_DANE=...` to `Environment`. Usługa nie czyta Twojego `.bashrc` ani zmiennych z terminala.
- `python3 kurier.py` to `ExecStart`. Program podaje się pełną ścieżką.
- „Okna nie zamykać” zastępuje sam systemd, a `Restart` pilnuje awarii.

## Trzy sekcje pliku

- `[Unit]`: opis i kolejność względem innych usług.
- `[Service]`: jak uruchomić program, na kim, z czym i co robić po awarii.
- `[Install]`: co ma się stać przy `enable`. Bez niej usługa działa do restartu.

`start` uruchamia teraz, `enable` włącza przy starcie systemu. To dwie różne rzeczy, a `enable --now` robi obie.

## Inne poprawne drogi

- `Restart=always` wznawia także po zwykłym zakończeniu programu. Dla serwera to rozsądny wybór.
- Zmienne w osobnym pliku przez `EnvironmentFile=`, wygodne przy większej liczbie ustawień.

## Gdzie to spotkasz

Tak uruchamia się własne aplikacje na VPS bez Dockera. W Docker Compose zobaczysz te same pojęcia: `working_dir`, `environment`, `user`, `restart`.
