Nikt nie może zalogować się na `app-02` przez SSH. Wczoraj po audycie zmienialiśmy ustawienia SSH i firewalla. Dopóki byliśmy zalogowani, wszystko wyglądało dobrze. Została tylko konsola u dostawcy i właśnie na niej jesteś.

Kuba, zespół infrastruktury

## Co wiemy

- Audyt kazał przenieść SSH na port 2222 i tak ma zostać.
- Na porcie 80 działa strona dla klientów.
- Drugi komputer w tej sieci to `biuro-01`. Z serwera wejdziesz na niego przez `ssh biuro-01`, a wrócisz przez `exit`. Stamtąd sprawdzisz, co widać z zewnątrz.

## Kiedy skończone

- Z biura działa `ssh -p 2222 app-02`.
- Strona nadal działa z zewnątrz.
- W firewallu otwarte są tylko porty, których naprawdę używamy: 80 i 2222.
- Po restarcie serwera nadal tak jest.
