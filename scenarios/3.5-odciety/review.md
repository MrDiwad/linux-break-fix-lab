## Przyczyna

SSH przeniesiono na port 2222, ale w firewallu ktoś otworzył `222`. Został też profil `OpenSSH`, który otwiera stary port 22.

Trwające sesje działały dalej, bo firewall przepuszcza połączenia już nawiązane. Problem wyszedł dopiero przy nowym logowaniu.

## Jak można było do tego dojść

1. `sudo ss -tlnp`: `sshd` słucha na 2222. Usługa jest zdrowa.
2. Z biura `ssh -p 2222 app-02` kończy się timeoutem, czyli podejrzany jest firewall.
3. `sudo ufw status`: otwarte `OpenSSH`, `80/tcp` i `222/tcp`. Portu 2222 nie ma.

## Rozwiązanie

```
sudo ufw allow 2222/tcp
sudo ufw delete allow 222/tcp
sudo ufw delete allow OpenSSH
```

## Bezpieczna kolejność przy zmianie portu SSH

1. Otwórz **nowy** port w firewallu.
2. Zmień port w konfiguracji i sprawdź ją: `sudo sshd -t`.
3. Zrestartuj SSH, ale nie zamykaj obecnej sesji.
4. Zaloguj się w drugim oknie na nowy port.
5. Dopiero gdy działa, zamknij stary port.

## Czy zmiana portu coś daje

Znika większość automatycznych prób w logach, ale to nie jest zabezpieczenie. Ważniejsze są klucze zamiast haseł i wyłączone logowanie roota.

## Gdzie to spotkasz

Na własnym VPS, prędzej czy później. Dlatego przed zmianą w SSH albo firewallu sprawdź, czy masz działającą konsolę u dostawcy.
