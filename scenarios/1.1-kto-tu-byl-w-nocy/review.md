## Co się wydarzyło

Trwało zwykłe zgadywanie haseł z kilku adresów, ale najważniejsze jest co innego: o 3:14 ktoś zalogował się **hasłem** na konto `backup`, po czterech nieudanych próbach. To jest wiadomość dla szefa, a nie liczba prób.

## Jak można było do tego dojść

1. `ls -l /var/log/auth.log*` pokazuje dwa pliki. Rotacja była o północy, więc część nocy jest w `auth.log.1`.
2. Złożenie nocy z dwóch plików:

```
cd /var/log
{ awk -F'[T+]' '$2 >= "22:00:00"' auth.log.1; awk -F'[T+]' '$2 < "06:00:00"' auth.log; } > ~/ssh-noc
```

3. Najczęstszy adres. `grep -o` omija kłopot z przesuniętymi kolumnami:

```
grep 'Failed password' ~/ssh-noc | grep -oE 'from [0-9.]+' | sort | uniq -c | sort -rn | head
```

4. Udane logowania: `grep Accepted ~/ssh-noc`.
5. W logu nginx najpierw składasz noc tak samo (godzina jest w czwartej kolumnie), a potem liczysz. Kod odpowiedzi to kolumna 9, ścieżka to 7, adres to 1:

```
awk '$9 == 404 {print $7}' ~/www-noc | sort | uniq -c | sort -rn | head
awk '{print $1}' ~/www-noc | sort -u | wc -l
```

## Pułapki

- Bez pliku `.1` tracisz dwie godziny. Z całym plikiem `.1` doliczasz cały wczorajszy dzień i wychodzi inny adres oraz inna ścieżka.
- `uniq` łączy tylko sąsiednie linie, dlatego wcześniej jest `sort`.

## Inne drogi

Całość da się zrobić samym `awk` z tablicami albo krótkim skryptem w Pythonie. W systemach z journald filtrujesz czas od razu: `journalctl -u ssh --since "yesterday 22:00" --until "06:00"`.

## Gdzie to spotkasz

Dokładnie to samo zrobisz na swoim VPS w queście 1. Udane logowanie hasłem to powód, żeby wyłączyć hasła w SSH i sprawdzić, co to konto robiło.
