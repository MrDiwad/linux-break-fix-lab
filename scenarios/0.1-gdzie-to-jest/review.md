## Rozwiązanie

```
grep -r 'db-07' /srv/firma
find /srv/firma -type f -printf '%s %p\n' | sort -n | tail -1
find /srv/firma -type f -name '*.log' | wc -l
find /srv/firma -name umowa.txt -ls
```

## Na co uważać

- Katalog `.cache` zaczyna się od kropki, więc zwykłe `ls` go pomija. `find` i `grep -r` go widzą.
- `stare.log` to katalog. Bez `-type f` wynik jest o jeden za duży.
- Wzorzec `'*.log'` weź w cudzysłów. Bez niego powłoka może go rozwinąć, zanim dostanie go `find`.

## Inne drogi

Największy plik znajdziesz też przez `du -a /srv/firma | sort -n`, tylko że na liście będą także katalogi.

## Gdzie to spotkasz

Na każdym serwerze, którego nie stawiałeś sam. `grep -r nazwa /etc` to często najszybsza droga do pliku z ustawieniem.
