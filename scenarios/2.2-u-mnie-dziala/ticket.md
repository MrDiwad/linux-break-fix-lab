Hej, postawiłem wczoraj API stanów magazynowych na `api-01`. U mnie na serwerze działa, `curl` zwraca wszystko jak trzeba. Magda ze swojego komputera w tej samej sieci dostaje „Connection refused”. Możesz zerknąć?

Igor, programista

## Co wiemy

- Usługa nazywa się `magazyn` i używa portu 8000.
- Magda łączy się po adresie IP serwera, na przykład `http://172.20.0.2:8000`. Aktualny adres pokaże `hostname -I`.
- Magdy nie ma dziś przy komputerze, ale z serwera też możesz odpytać go po jego adresie IP.

## Kiedy skończone

- API odpowiada na porcie 8000 po adresie IP serwera i nadal po `localhost`.
- Odpowiada usługa `magazyn`, także po restarcie serwera.
