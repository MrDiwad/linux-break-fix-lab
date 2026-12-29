cd /var/log
set -- $(cat auth.log auth.log.1 | grep 'Failed password' | grep -oE 'from [0-9.]+' | sort | uniq -c | sort -rn | head -1)
printf 'ssh_ip: %s\nssh_proby: %s\nssh_konto: backup\nwww_404: %s\nwww_adresy: %s\n' "$3" "$1" "$(cat nginx/access.log nginx/access.log.1 | awk '$9==404{print $7}' | sort | uniq -c | sort -rn | awk 'NR==1{print $2}')" "$(cat nginx/access.log* | awk '{print $1}' | sort -u | wc -l)" > /home/dawid/raport.txt
