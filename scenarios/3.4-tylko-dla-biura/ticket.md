Panel administracyjny na `panel-02` jest otwarty dla całego świata. Ma być dostępny tylko z naszego biura.

Paweł, bezpieczeństwo

## Co wiemy

- Panel działa na porcie 9090, strona dla klientów na porcie 80.
- Biuro ma stały adres `10.80.64.11`.
- Możesz sprawdzać z dwóch stron: `ssh biuro-01` to komputer w biurze, `ssh obcy-01` to komputer spoza biura.
- `obcy-01` ma podobny adres, ale nie jest nasz.

## Kiedy skończone

- Panel otwiera się z biura, a z `obcy-01` nie.
- Strona na porcie 80 działa dla wszystkich.
- SSH z biura nadal działa.
- Po restarcie serwera nadal tak jest.
