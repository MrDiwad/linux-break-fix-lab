## Przyczyna

Po przenosinach plik `zgloszenia.csv` należał do `root:root` z prawami 600. Usługa działa na użytkowniku `formularz`, więc nie mogła w nim pisać.

## Jak można było do tego dojść

1. Próbne zgłoszenie zwraca `blad serwera`.
2. `sudo journalctl -u formularz -n 5` pokazuje `Permission denied` i ścieżkę pliku.
3. `ls -l /var/lib/formularz` pokazuje właściciela `root`, a `systemctl cat formularz` linijkę `User=formularz`.

## Rozwiązanie

```
sudo chown formularz:formularz /var/lib/formularz/zgloszenia.csv
```

Restart nie jest potrzebny: program otwiera plik przy każdym zgłoszeniu.

## Dlaczego nie `chmod 622`, 666 ani 777

Formularz by zadziałał, ale dane klientów mógłby czytać i zmieniać każdy użytkownik serwera. Przy 622 nikt obcy ich nie przeczyta, ale każdy może dopisać śmieci albo wyczyścić plik. Zanim sięgniesz po `chmod`, sprawdź, czy nie chodzi po prostu o właściciela.

## Gdzie to spotkasz

Prawie zawsze po kopiowaniu plików przez `sudo cp` albo rozpakowaniu kopii jako root. Kopia z zachowaniem właściciela to `sudo cp -a`. To samo zobaczysz przy wolumenach Dockera.
