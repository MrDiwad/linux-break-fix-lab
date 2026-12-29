sleep 1; ip=$(hostname -I | awk '{print $1}')
curl -s -m 2 http://localhost:8000/ | grep -q paleta && ! curl -s -m 2 "http://$ip:8000/" >/dev/null
