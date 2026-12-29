install -d -o panel /run/panel
systemctl stop panel
setsid runuser -u panel -- /opt/panel/panel.py >/dev/null 2>&1 </dev/null &
sleep 1
