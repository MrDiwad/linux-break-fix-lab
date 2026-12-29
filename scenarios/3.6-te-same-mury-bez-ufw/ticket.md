Na `www-05` nie ma ufw i nie będzie, bo klient wymaga czystego iptables. Potrzebujemy takich samych murów jak na `www-04`.

Kuba, zespół infrastruktury

## Co wiemy

- `iptables` jest zainstalowany, na razie bez żadnych reguł.
- Jest też pakiet `iptables-persistent`, który wczytuje reguły przy starcie z `/etc/iptables/rules.v4`.
- Raporty na porcie 8000 są tylko dla samego serwera.
- Drugi komputer w tej sieci to `biuro-01`. Z serwera wejdziesz na niego przez `ssh biuro-01`, a wrócisz przez `exit`. Stamtąd sprawdzisz, co widać z zewnątrz.
- Masz konsolę awaryjną, więc zły firewall Cię tu nie odetnie. Na VPS nie miałbyś tyle szczęścia.

## Kiedy skończone

- Z zewnątrz działają tylko strona (port 80) i SSH (port 22), wszystko inne jest zablokowane.
- Na samym serwerze raporty nadal działają pod `http://localhost:8000`.
- Serwer nadal może sam łączyć się na zewnątrz, na przykład `ssh biuro-01`.
- Po restarcie serwera nadal tak jest.
