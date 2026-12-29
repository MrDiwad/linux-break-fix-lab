b=$(getent hosts biuro-01 | awk '{print $1}'); ufw delete allow 9090/tcp; ufw allow from ${b%.*}.0/24 to any port 9090 proto tcp
