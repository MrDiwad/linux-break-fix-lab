printf '[Service]\nUser=kurier\nWorkingDirectory=/opt/kurier\nEnvironment=KURIER_DANE=/srv/kurier\nExecStart=/usr/bin/python3 kurier.py\nRestart=on-failure\nRestartSec=2\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/kurier.service
systemctl daemon-reload; systemctl enable --now kurier
