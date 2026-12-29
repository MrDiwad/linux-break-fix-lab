b=$(getent hosts biuro-01 | awk '{print $1}'); ufw allow from $b to any port 9090 proto tcp; ufw delete allow 9090/tcp
