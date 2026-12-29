## Rozwiązanie

```
sudo tar -tzf /var/backups/strona.tar.gz
sudo tar -xzf /var/backups/strona.tar.gz -C / var/www/strona/cennik.html var/www/strona/img
```

Pierwsza komenda tylko wypisuje zawartość. Druga rozpakowuje wskazane pliki względem `/`.

## Litery w `tar`

- `c` tworzy, `t` wypisuje, `x` rozpakowuje.
- `z` oznacza gzip, `f` podaje nazwę pliku archiwum.
- `-C` to katalog, względem którego pracuje.

## Druga, spokojniejsza droga

```
mkdir /tmp/kopia
sudo tar -xzf /var/backups/strona.tar.gz -C /tmp/kopia
sudo cp -a /tmp/kopia/var/www/strona/cennik.html /tmp/kopia/var/www/strona/img /var/www/strona/
```

`cp -a` zachowuje właściciela, prawa i daty. Zwykłe `sudo cp` zrobiłoby z plików własność roota.

## Pułapka

Rozpakowanie całej kopii cofa też wszystko, co zmieniło się od nocy. Dlatego przywraca się tylko to, czego brakuje.

## Gdzie to spotkasz

Przywracanie pojedynczego pliku zdarza się dużo częściej niż odtwarzanie całego serwera. Kopia, z której nikt nigdy niczego nie przywracał, to tylko nadzieja, że zadziała.
