Cześć, aplikacja kurierska działa tylko wtedy, gdy Tomek ma otwarte okno terminala. Wczoraj zamknął laptopa i magazyn stanął na godzinę. Zrób z tego porządną usługę, proszę.

Tomek zostawił instrukcję w `/opt/kurier/README`.

Iza, magazyn

## Kiedy skończone

- Aplikacja działa jako usługa systemd o nazwie `kurier` i odpowiada pod `http://localhost:8090`.
- Pracuje na użytkowniku `kurier`, który już istnieje.
- Widzi dotychczasowe przesyłki.
- Po awarii wraca sama w ciągu 15 sekund.
- Po restarcie serwera też wstaje sama.
