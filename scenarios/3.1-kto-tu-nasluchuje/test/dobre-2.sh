p=$(ss -tlnp | grep ':80 ' | grep -o 'pid=[0-9]*' | cut -d= -f2)
u=$(ps -o unit= -p "$p"); l=$(ss -tlnH | awk '$4 ~ /^127.0.0.1:/ {split($4,a,":"); print a[2]}')
z=$(ss -tlnH | awk '$4 ~ /^0.0.0.0:/ {split($4,a,":"); print a[2]}' | while read -r x; do ufw status | grep -q "^$x/" || echo "$x"; done)
o=$(ufw status | awk -F/ '/^[0-9]+\/tcp +ALLOW/ {print $1}' | sort -u | while read -r x; do ss -tlnH | grep -q ":$x " || echo "$x"; done)
printf 'usluga_80:%s\ntylko_lokalny:%s\nzablokowany:%s\notwarty_pusty:%s\n' "$u" "$l" "$z" "$o" > /home/dawid/raport.txt
