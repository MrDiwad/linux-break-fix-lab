[ -s /var/log/auth.log ] && [ -s /var/log/auth.log.1 ] && [ -s /var/log/nginx/access.log.1 ] && grep -q '^ssh_ip:$' /home/dawid/raport.txt
