Cześć, monitoring w nocy marudził na `brama-01`. Zanim pójdę z tym do szefa, potrzebuję kilku konkretów. Chodzi o noc **od 22:00 wczoraj do 6:00 dziś**.

Kuba, zespół infrastruktury

## Co wiemy

- Logowania SSH zapisują się w `/var/log/auth.log`, a ruch na stronie w `/var/log/nginx/access.log`.
- Logi są codziennie o północy rotowane.

## Kiedy skończone

W pliku `/home/dawid/raport.txt` czekają pytania. Dopisz odpowiedź po dwukropku w każdej linii:

- `ssh_ip`: z którego adresu było najwięcej nieudanych prób podania hasła
- `ssh_proby`: ile ich było z tego adresu
- `ssh_konto`: na jakie konto ktoś w nocy skutecznie się zalogował
- `www_404`: o jaką ścieżkę najczęściej pytano z wynikiem 404
- `www_adresy`: ile różnych adresów IP odwiedziło stronę
