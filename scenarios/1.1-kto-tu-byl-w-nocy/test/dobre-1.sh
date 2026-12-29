cd /var/log
{ awk -F'[T+]' '$2 >= "22:00:00"' auth.log.1; awk -F'[T+]' '$2 < "06:00:00"' auth.log; } > /root/s
{ awk '{split($4,a,":"); if (a[2] >= 22) print}' nginx/access.log.1; awk '{split($4,a,":"); if (a[2] < 6) print}' nginx/access.log; } > /root/w
set -- $(grep 'Failed password' /root/s | grep -oE 'from [0-9.]+' | sort | uniq -c | sort -rn | head -1)
{ echo "ssh_ip: $3"; echo "ssh_proby: $1"; echo "ssh_konto: $(grep Accepted /root/s | sed 's/.* for \([^ ]*\) from.*/\1/')"
echo "www_404: $(awk '$9 == 404 {print $7}' /root/w | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')"; echo "www_adresy: $(awk '{print $1}' /root/w | sort -u | wc -l)"; } > /home/dawid/raport.txt
