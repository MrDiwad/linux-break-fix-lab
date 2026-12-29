cd /home/stazysta
setsid setpriv --reuid stazysta --regid stazysta --init-groups python3 symulacja.py >/dev/null 2>&1 </dev/null &
sleep 0.5
systemctl show -p MainPID --value faktury > /run/.faktury
