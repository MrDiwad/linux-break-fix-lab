mkdir -p /etc/systemd/system/multi-user.target.wants; ln -s /etc/systemd/system/kantyna.service /etc/systemd/system/multi-user.target.wants/; systemctl daemon-reload; systemctl start kantyna
