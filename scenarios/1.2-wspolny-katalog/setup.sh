set -e
for u in ania bartek celina; do useradd -m -s /bin/bash $u; done
install -d -m 755 -o ania -g ania /srv/oferta
install -d -m 755 -o bartek -g bartek /srv/oferta/grafika
printf 'Oferta 2027\n\n1. Zakres\n2. Terminy\n' > /srv/oferta/oferta.txt
printf 'pozycja;cena\nprojekt;4200\nwdrozenie;7800\n' > /srv/oferta/wycena.csv
printf 'logo: wersja robocza\n' > /srv/oferta/grafika/opis.txt
chown ania:ania /srv/oferta/oferta.txt; chown bartek:bartek /srv/oferta/wycena.csv /srv/oferta/grafika/opis.txt
chmod 640 /srv/oferta/wycena.csv
old=$(date -d '-3 days 13:5' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
