sleep 1; curl -sv -m 3 https://sklep.firma.lan/ 2>&1 | grep -q 'expired' && curl -sk -m 3 https://sklep.firma.lan/ | grep -q otwarty
