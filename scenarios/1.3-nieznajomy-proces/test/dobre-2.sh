for _ in $(seq 10); do ss -tln | grep -q 9187 && break; sleep 0.5; done
p=$(pgrep -f '[z]bieracz.py' | tail -1)
printf 'uzytkownik:%s\nplik:%s/zbieracz.py\nstart:%s\nport:%s\ndane:%s\n' "$(ps -o user= -p $p)" "$(readlink /proc/$p/cwd)" "$(grep -rl zbieracz /etc/cron*)" "$(ss -tlnpH | grep "pid=$p," | awk '{split($4,a,":"); print a[2]}')" "$(readlink /proc/$p/fd/* | grep /var/lib)" > /home/dawid/raport.txt
