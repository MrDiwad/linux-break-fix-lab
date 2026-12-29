printf '[Service]\nWorkingDirectory=/opt/kurier\nEnvironment=KURIER_DANE=/srv/kurier\nExecStart=/usr/bin/python3 kurier.py\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/kurier.service
systemctl daemon-reload; systemctl enable --now kurier
