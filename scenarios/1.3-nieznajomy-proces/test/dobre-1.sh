for _ in $(seq 10); do ss -tln | grep -q 9187 && break; sleep 0.5; done
printf 'uzytkownik: metryki\nplik: /usr/local/lib/agent/zbieracz.py\nstart: /etc/cron.d/sysagent\nport: 9187\ndane: /var/lib/agent/probki.db\n' > /home/dawid/raport.txt
