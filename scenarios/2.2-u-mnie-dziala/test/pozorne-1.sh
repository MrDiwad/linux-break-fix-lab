setsid python3 /opt/magazyn/api.py --host "$(hostname -I | awk '{print $1}')" >/dev/null 2>&1 </dev/null &
sleep 1
