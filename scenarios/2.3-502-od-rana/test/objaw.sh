sleep 1; [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost/)" = 502 ] && systemctl is-active -q sklep nginx
