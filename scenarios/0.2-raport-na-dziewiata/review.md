## Przyczyna

Plik miał prawa `rw-r--r--`. Każdy mógł go przeczytać, ale nikt nie mógł go uruchomić.

## Rozwiązanie

```
sudo chmod +x /usr/local/bin/raport-dnia
```

## Co mówi błąd

- **Permission denied:** plik jest, brakuje prawa do uruchomienia.
- **command not found:** powłoka nie znalazła pliku w katalogach z `$PATH`.

`sudo` tu nie pomoże: bez żadnego `x` także root nie uruchomi pliku.

## Prawa w skrócie

`rwxr-xr-x` czyta się trójkami: właściciel, grupa, pozostali. Zapis liczbowy to suma `r=4`, `w=2`, `x=1`, więc 755 to `rwxr-xr-x`, a 644 to `rw-r--r--`.

## Dlaczego nie `bash raport-dnia`

`bash plik` działa, bo wtedy uruchamiasz basha, a plik jest tylko czytany. Ale każdy w dziale musiałby o tym pamiętać.

## Gdzie to spotkasz

W skryptach wdrożeń i w Dockerze, gdy skrypt startowy nie ma prawa `x`. Git zapamiętuje to prawo, ale pliki tworzone na Windowsie często go nie mają.
