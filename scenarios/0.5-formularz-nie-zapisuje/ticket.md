Od wczoraj formularz kontaktowy zwraca błąd i zgłoszenia przepadają. Wczoraj przenosiliśmy dane ze starego serwera, poza tym nic się nie zmieniło.

Olek, obsługa klienta

## Co wiemy

- Formularz przyjmuje usługa `formularz`. Próbne zgłoszenie wyślesz tak: `curl -d 'proba' http://localhost:8060/`
- Zgłoszenia trafiają do `/var/lib/formularz/zgloszenia.csv`.

## Kiedy skończone

- Nowe zgłoszenia się zapisują.
- Stare zgłoszenia zostają.
- To dane klientów, więc inni użytkownicy serwera nie mogą ich czytać ani zmieniać.
