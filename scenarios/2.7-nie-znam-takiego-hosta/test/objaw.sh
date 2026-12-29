sleep 1; su - dawid -c aktualizuj 2>&1 | grep -qi 'could not resolve' && dig +short repo.firma.lan | grep -q '^[0-9]'
