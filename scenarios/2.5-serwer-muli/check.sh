say() { if [ "$1" = 0 ]; then printf 'ok\t%s\n' "$2"; else printf 'nie\t%s\n' "$2"; fi; }

for _ in $(seq 6); do curl -s -m 3 http://localhost/ | grep -q Galeria && break; sleep 1; done
curl -s -m 3 http://localhost/ | grep -q Galeria; say $? 'Strona działa'
sleep 4
u() { sed -n 's/^usage_usec //p' /sys/fs/cgroup/cpu.stat; }
a=$(u); sleep 6; b=$(u); [ $(( (b - a) / 60000 )) -lt 40 ]; say $? 'Procesor przez większość czasu odpoczywa'
s=$(cat /var/lib/galeria/ostatnio 2>/dev/null || echo 0); p=$(sed -n 's/^co_ile_sekund *= *//p' /etc/galeria.conf)
systemctl is-active -q galeria && [ $(( $(date +%s) - s )) -lt 620 ] && [ "${p:-9999}" -le 600 ]; say $? 'Miniatury odświeżają się co najmniej raz na 10 minut'
exit 0
