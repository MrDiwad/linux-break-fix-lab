Od wczoraj nie idą aktualizacje na `app-04`. Skrypt `aktualizuj` mówi, że nie zna hosta `repo.firma.lan`. Najdziwniejsze, że administrator DNS sprawdzał i u niego nazwa działa. Wczoraj ktoś „utwardzał” ten serwer według jakiejś listy.

Kuba, zespół infrastruktury

## Co wiemy

- `repo.firma.lan` stoi na razie na tej samej maszynie, ale za tydzień się przeniesie. Dlatego adres ma pochodzić z DNS, a nie być wpisany na sztywno.
- Serwera DNS nie ruszamy, działa dobrze.

## Kiedy skończone

- `aktualizuj` kończy się bez błędu.
- Nazwa `repo.firma.lan` jest odczytywana z DNS dla każdego programu na tym serwerze.
- Po restarcie serwera nadal tak jest.
