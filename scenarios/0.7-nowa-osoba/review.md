## Rozwiązanie

```
sudo useradd -m -s /bin/bash -G projekt ola
sudo passwd ola
sudo usermod --expiredate 1 marek
```

Sprawdzenie: `id ola`, `sudo su - ola`, `sudo chage -l marek`.

## Po co te opcje

- `-m` tworzy katalog domowy.
- `-s /bin/bash` ustawia powłokę. Domyślna w `useradd` na Debianie to `sh`.
- `-G projekt` dodaje do grupy.

Istniejącą osobę dodasz do grupy przez `sudo usermod -aG projekt ola`. **Bez `-a`** nowa lista zastąpi wszystkie dotychczasowe grupy, a to potrafi odebrać komuś `sudo`.

## Dlaczego nie samo `passwd -l`

`passwd -l` blokuje tylko hasło. Klucz z `~/.ssh/authorized_keys` działa dalej, więc były pracownik nadal by wchodził. Wygaszenie konta zamyka obie drogi, a pliki i właściciel zostają.

## Inne poprawne drogi

- `sudo usermod -s /usr/sbin/nologin marek`: konto jest, ale nie da się na nim pracować.
- `sudo passwd -l marek` razem z usunięciem pliku `authorized_keys`.

## Gdzie to spotkasz

To jedno z najczęstszych zadań juniora. Przy odejściu pracownika sprawdza się też jego zadania w `cron`, dostępy do innych systemów i hasła, które znał cały zespół.
