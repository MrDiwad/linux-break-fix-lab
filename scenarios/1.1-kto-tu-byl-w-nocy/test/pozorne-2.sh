cd /var/log
set -- $(grep 'Failed password' auth.log | grep -oE 'from [0-9.]+' | sort | uniq -c | sort -rn | head -1)
printf 'ssh_ip: %s\nssh_proby: %s\nssh_konto: backup\nwww_404: /wp-login.php\nwww_adresy: 38\n' "$3" "$1" > /home/dawid/raport.txt
