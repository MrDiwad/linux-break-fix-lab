## Rozwiązanie

```
ps aux --sort=-%cpu | head
sudo kill -9 PID
```

PID bierzesz z drugiej kolumny `ps`.

## Prośba i przymus

- `kill PID` wysyła `SIGTERM`: „zakończ się”. Program może posprzątać, zapisać dane albo, jak tutaj, zignorować.
- `kill -9 PID` wysyła `SIGKILL`. Program go nie widzi, jądro po prostu go usuwa.

Zaczynaj od zwykłego `kill`. Po `-9` program nie zapisze danych i może zostawić po sobie bałagan.

## Pułapka

`killall python3` albo `pkill python` zabiłby też `faktury`. Przed `pkill` sprawdź, w co trafi: `pgrep -af symulacja`.

## Inne poprawne drogi

- `sudo pkill -9 -f symulacja.py`
- `sudo pkill -9 -u stazysta`, czyli wszystko, co należy do tego użytkownika.
- W `top` klawisz `k`.

## Gdzie to spotkasz

Gdy program jest usługą, użyj `systemctl stop`, a nie `kill`. Systemd sam wyśle `SIGTERM`, a po 90 sekundach `SIGKILL`. `docker stop` działa tak samo, tylko czeka 10 sekund.
