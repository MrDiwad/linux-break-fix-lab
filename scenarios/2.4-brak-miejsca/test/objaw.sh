curl -s -m 5 -X POST http://localhost:8070/skan | grep -q 'No space left' && [ "$(df --output=avail -k /srv/archiwum | tail -1)" -lt 300 ] && [ "$(du -sk /srv/archiwum | cut -f1)" -lt 20000 ]
