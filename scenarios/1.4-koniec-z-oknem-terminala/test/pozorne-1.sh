printf '[Service]\nUser=kurier\nWorkingDirectory=/opt/kurier\nEnvironment=KURIER_DANE=/srv/kurier\nExecStart=/usr/bin/python3 kurier.py\nRestart=always\n' > /etc/systemd/system/kurier.service
systemctl daemon-reload; systemctl start kurier
