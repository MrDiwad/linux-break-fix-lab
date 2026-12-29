Skaner w sekretariacie od godziny nie zapisuje dokumentów. Aplikacja zwraca „No space left on device”. Kolega z poprzedniej zmiany coś już kasował, ale mówi, że „nic to nie dało, a przecież plik był ogromny”.

Beata, sekretariat

## Co wiemy

- Skany trafiają na osobny dysk `/srv/archiwum`. Celowo jest mały, bo to maszyna testowa.
- Zapis przyjmuje usługa `skaner`. Próbny skan wyślesz komendą `curl -X POST http://localhost:8070/skan`.
- Restart całego serwera odpada do wieczora.

## Kiedy skończone

- Próbny skan się zapisuje.
- Na `/srv/archiwum` jest co najmniej 30 MB wolnego.
- Wszystkie dotychczasowe skany z `/srv/archiwum/skany` zostają. To dokumenty klientów.
