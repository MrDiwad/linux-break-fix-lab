Nowy serwer `www-04` jedzie jutro do internetu, a nie ma na nim żadnego firewalla. Każdy może wejść na raporty na porcie 9000, a to dane tylko dla nas. Postaw mury, proszę.

Kuba, zespół infrastruktury

## Co wiemy

- ufw jest zainstalowany, ale wyłączony.
- Drugi komputer w tej sieci to `biuro-01`. Z serwera wejdziesz na niego przez `ssh biuro-01`, a wrócisz przez `exit`. Stamtąd sprawdzisz, co widać z zewnątrz.
- Masz konsolę awaryjną, więc zły firewall Cię tu nie odetnie. Na VPS nie miałbyś tyle szczęścia.

## Kiedy skończone

- Z zewnątrz działają tylko strona (port 80) i SSH (port 22).
- Wszystko inne jest zablokowane, także porty, które ktoś otworzy w przyszłości.
- Na samym serwerze raporty nadal działają pod `http://localhost:9000`.
- Po restarcie serwera nadal tak jest.
