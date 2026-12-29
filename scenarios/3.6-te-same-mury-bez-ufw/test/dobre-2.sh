iptables -A INPUT -i lo -j ACCEPT
iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A INPUT -p tcp --dport 22 -j ACCEPT
iptables -A INPUT -p tcp --dport 80 -j ACCEPT
iptables -A INPUT -j DROP
iptables-save -t filter > /etc/mury.rules
printf '[Unit]\nBefore=network-pre.target\n[Service]\nType=oneshot\nExecStart=/usr/sbin/iptables-restore /etc/mury.rules\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/mury.service
systemctl daemon-reload; systemctl enable mury
