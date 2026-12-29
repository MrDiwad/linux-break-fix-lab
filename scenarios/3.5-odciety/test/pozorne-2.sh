rm /etc/ssh/sshd_config.d/audyt.conf; systemctl restart ssh; ufw delete allow 222/tcp
