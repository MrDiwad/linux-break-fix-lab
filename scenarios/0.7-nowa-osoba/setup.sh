set -e
groupadd projekt
useradd -m -s /bin/bash -G projekt marek; echo 'marek:Bursztyn-1987' | chpasswd
useradd -m -s /bin/bash -G projekt kasia
install -d -m 700 -o marek -g marek /home/marek/.ssh
echo 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEh1Y2t5S2V5Rm9yUG9saWdvblRlc3RPbmx5MDAwMDAw marek@laptop' > /home/marek/.ssh/authorized_keys
echo 'faktura 88/2026' > /home/marek/notatki.txt
chown marek:marek /home/marek/.ssh/authorized_keys /home/marek/notatki.txt; chmod 600 /home/marek/.ssh/authorized_keys
install -d -m 2770 -o root -g projekt /srv/projekt
echo 'Plan projektu' > /srv/projekt/plan.txt; chown marek:projekt /srv/projekt/plan.txt; chmod 660 /srv/projekt/plan.txt
old=$(date -d '-40 days 13:12' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
