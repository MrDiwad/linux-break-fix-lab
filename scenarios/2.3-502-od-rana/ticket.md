Klienci od rana widzą na stronie sklepu „502 Bad Gateway”. Wczoraj wieczorem robiliśmy porządki w kontach i usługach na `www-01`, bo audyt wytknął, że wszystko chodzi na jednym użytkowniku. Podobno „nic takiego nie zmienialiśmy”.

Alert z monitoringu, dopisek: Paweł

## Co wiemy

- Stronę podaje nginx na porcie 80.
- Za nim stoi aplikacja, usługa `sklep`.

## Kiedy skończone

- `http://localhost/` pokazuje sklep.
- Zalecenia audytu zostają: aplikacja działa na użytkowniku `sklep`, a procesy robocze nginx na `www-data`.
- Po restarcie serwera nadal działa.
