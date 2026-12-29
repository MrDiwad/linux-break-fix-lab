# Maszyna do zadań sieciowych: to samo co baza, a do tego SSH i firewall.
# Z tego samego obrazu powstają serwer i komputery, z których się go sprawdza.
FROM poligon-base
RUN apt-get update \
 && apt-get install -y --no-install-recommends openssh-server openssh-client iptables ufw tcpdump \
 && rm -rf /var/lib/apt/lists/* \
 # Klucz działa tylko między maszynami poligonu, które nie widzą internetu.
 && install -d -m 700 -o dawid -g dawid /home/dawid/.ssh \
 && ssh-keygen -q -t ed25519 -N '' -C dawid -f /home/dawid/.ssh/id_ed25519 \
 && cp /home/dawid/.ssh/id_ed25519.pub /home/dawid/.ssh/authorized_keys \
 && echo "* $(cut -d' ' -f1,2 /etc/ssh/ssh_host_ed25519_key.pub)" > /home/dawid/.ssh/known_hosts \
 && chown -R dawid:dawid /home/dawid/.ssh \
 && sed -i 's/^IPT_SYSCTL=.*/#&/' /etc/default/ufw \
 && systemctl enable ssh ufw \
 && { find /etc /opt /srv /home /usr/local /var/lib -newer /etc/timezone -exec touch -h -d "$(date -d '-200 days 09:15' '+%F %T')" {} + 2>/dev/null || true; }
