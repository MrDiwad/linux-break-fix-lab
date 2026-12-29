Klienci dzwonią, że przeglądarka straszy ich przed naszym sklepem: „Połączenie nie jest prywatne”. Certyfikat miał być wymieniony, nowe pliki na pewno przyszły.

Hania, sprzedaż

## Co wiemy

- Sklep to `https://sklep.firma.lan`, podaje go nginx.
- Certyfikaty z kolejnych zamówień leżą w `/etc/ssl/firma`, każdy w swoim katalogu. Wystawia je firmowy urząd, któremu ten serwer ufa.

## Kiedy skończone

- `curl https://sklep.firma.lan` działa bez ostrzeżeń i bez opcji `-k`.
- Certyfikat jest ważny i wystawiony na `sklep.firma.lan`.
- Po restarcie serwera nadal tak jest.
