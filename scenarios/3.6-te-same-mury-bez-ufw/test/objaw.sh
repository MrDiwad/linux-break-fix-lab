b() { runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=5 biuro-01 "$@" 2>/dev/null; }
sleep 1
b curl -s -m 3 http://www-05:8000/ | grep -q Raport && [ "$(iptables -S INPUT)" = '-P INPUT ACCEPT' ] && ! command -v ufw
