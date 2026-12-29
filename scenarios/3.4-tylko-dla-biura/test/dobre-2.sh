b=$(getent hosts biuro-01 | awk '{print $1}'); ufw insert 1 allow from $b to any port 9090; ufw insert 2 deny from any to any port 9090
