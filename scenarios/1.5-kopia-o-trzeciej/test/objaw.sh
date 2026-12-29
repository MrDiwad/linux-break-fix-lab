! systemctl cat kopia.timer >/dev/null 2>&1 && [ $(ls /srv/kopie | wc -l) = 9 ]
