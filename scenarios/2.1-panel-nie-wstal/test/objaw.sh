sleep 8
! curl -s -m 2 http://localhost:8080/ >/dev/null && systemctl is-enabled -q panel && [ "$(systemctl is-active panel)" = failed ]
