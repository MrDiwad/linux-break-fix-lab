## Rozwiązanie

```
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw enable
sudo ufw status verbose
```

## Dlaczego w tej kolejności

Reguły można dodać przy wyłączonej zaporze. Gdy najpierw zrobisz `enable`, nowe połączenia SSH są od razu blokowane. Obecna sesja zwykle jeszcze działa, ale po rozłączeniu już nie wejdziesz.

Na prawdziwym serwerze: zostaw otwartą obecną sesję i sprawdź logowanie w **drugim** oknie, zanim zamkniesz pierwsze.

## Domyślnie zamknięte

`deny (incoming)` blokuje wszystko, czego nie wymienisz. Odwrotna droga, czyli wszystko otwarte i blokowanie pojedynczych portów, zawodzi, gdy ktoś uruchomi nową usługę i zapomni o regule.

## Dlaczego localhost działa

ufw zawsze przepuszcza ruch wewnątrz serwera, czyli przez interfejs `lo`.

## Gdzie to spotkasz

To Twój quest 1. Pamiętaj, że porty wystawione przez Dockera (`-p 9000:9000`) omijają reguły ufw.
