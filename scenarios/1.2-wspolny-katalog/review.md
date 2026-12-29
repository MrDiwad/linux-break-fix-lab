## O co chodziło

O prawach do pliku decyduje chwila jego powstania: właścicielem jest twórca, a grupą jego grupa główna. Plik Ani ma więc grupę `ania` i Bartek nic z nim nie zrobi. Dlatego ręczne `chmod` pomaga tylko do następnego pliku.

## Rozwiązanie

```
sudo groupadd oferta
sudo usermod -aG oferta ania
sudo usermod -aG oferta bartek
sudo chgrp -R oferta /srv/oferta
sudo chmod -R g+rwX,o+rX /srv/oferta
sudo find /srv/oferta -type d -exec chmod g+s {} +
```

- `g+s` na katalogu to setgid: nowe pliki i podkatalogi przejmują grupę katalogu.
- Duże `X` daje prawo wejścia katalogom, ale nie robi programów ze zwykłych plików.
- Celina nie jest w grupie, więc zostaje jej odczyt dla wszystkich pozostałych.

Sprawdzasz to z prawdziwego konta: `sudo su - bartek`.

## Czemu grupa dostaje prawo zapisu

Decyduje o tym `umask`. W Debianie, gdy grupa główna nazywa się tak jak użytkownik, zwykłe logowanie ustawia `umask` 002 i grupa może pisać. Na systemach z 022 nowe pliki byłyby dla grupy tylko do odczytu. Sprawdzisz to komendą `umask`.

## Druga droga: ACL

```
sudo setfacl -R -m u:ania:rwX,u:bartek:rwX,u:celina:rX /srv/oferta
sudo setfacl -R -d -m u:ania:rwX,u:bartek:rwX,u:celina:rX /srv/oferta
```

Opcja `-d` ustawia prawa domyślne dla wszystkiego, co powstanie, niezależnie od `umask`. ACL przydaje się też, gdy odczyt ma mieć tylko Celina, a nie każde konto. Stan pokazuje `getfacl`.

## Dlaczego nie 777

`chmod -R 777` pozwala pisać każdemu kontu, także Celinie i przejętej usłudze, a nowych plików i tak nie obejmuje.

## Gdzie to spotkasz

W wolumenach Dockera, gdzie proces w kontenerze ma inny numer użytkownika niż Ty, i w katalogach wdrożeń, do których pisze i człowiek, i CI. Członkostwo w grupie działa dopiero po ponownym zalogowaniu, co zaskakuje zwłaszcza przy grupie `docker`.
