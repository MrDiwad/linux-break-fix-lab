Nowy sklep na `sklep-02` działa, gdy sprawdzam go na serwerze. Z biura strona kręci się i kręci, aż przeglądarka się poddaje. Port w firewallu na pewno otwierałem.

Igor, programista

## Co wiemy

- Sklep to usługa `sklep` na porcie 8080.
- Na serwerze działa też baza na porcie 3306. Z zewnątrz ma być niedostępna.
- Drugi komputer w tej sieci to `biuro-01`. Z serwera wejdziesz na niego przez `ssh biuro-01`, a wrócisz przez `exit`. Stamtąd sprawdzisz, co widać z zewnątrz.

## Kiedy skończone

- Z biura działa `http://sklep-02:8080`.
- Firewall nadal chroni resztę portów.
- Po restarcie serwera nadal tak jest.
