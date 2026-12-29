## Przyczyna

Usługa `galeria` przelicza miniatury w kółko. W `/etc/galeria.conf` jest `co_ile_sekund = 0`, więc nową rundę zaczyna od razu po poprzedniej.

## Jak można było do tego dojść

1. `top` pokazuje kilka procesów `python3` z dużym zużyciem procesora. Ich numery co chwilę się zmieniają.
2. `ps -ef --forest` pokazuje, że wszystkie są dziećmi `harmonogram.py`.
3. `systemctl status PID` wskazuje usługę `galeria`, a `systemctl cat galeria` jej skrypt.
4. W skrypcie widać, że przerwę między rundami czyta z `/etc/galeria.conf`.

## Rozwiązanie

Ustaw na przykład `co_ile_sekund = 300`, a potem `sudo systemctl restart galeria`.

## Jak czytać `top`

- **%CPU:** zużycie przez proces. 100% to jeden cały rdzeń.
- **load average:** ile procesów średnio czekało na procesor lub dysk, z 1, 5 i 15 minut. Porównuj z liczbą rdzeni (`nproc`).
- **us, sy, wa:** programy, jądro, czekanie na dysk. Duże `wa` oznacza, że winny jest dysk, a nie procesor.

W kontenerze `load average` pokazuje cały komputer, a nie tylko tę maszynę.

## Inne poprawne drogi

`CPUQuota=20%` w pliku usługi ogranicza jej procesor bez zmiany ustawień. Dobre jako szybka pomoc, ale przyczyna zostaje.

## Dlaczego nie skróty

- `kill` na procesach potomnych: za chwilę są nowe.
- `disable galeria`: procesor odpocznie, a miniatury przestaną się odświeżać.
- `renice`: strona przyspieszy, a procesor dalej będzie pracował na 100%.

## Gdzie to spotkasz

Przy pętlach bez przerwy, zadaniach crona, które trwają dłużej niż odstęp między nimi, i programach, które po błędzie próbują od nowa bez czekania.
