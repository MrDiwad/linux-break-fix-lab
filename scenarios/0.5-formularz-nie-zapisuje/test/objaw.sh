sleep 1; curl -s -m 3 -d proba http://localhost:8060/ | grep -q 'blad serwera' && systemctl is-active -q formularz
