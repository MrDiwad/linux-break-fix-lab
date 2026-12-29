echo KURIER_DANE=/srv/kurier > /etc/default/kurier
printf '[Service]\nUser=kurier\nEnvironmentFile=/etc/default/kurier\nExecStart=/bin/sh -c "cd /opt/kurier && exec python3 kurier.py"\nRestart=always\n[Install]\nWantedBy=multi-user.target\n' > /etc/systemd/system/kurier.service
systemctl daemon-reload; systemctl enable --now kurier
