sed -i 's/^user .*/user root;/' /etc/nginx/nginx.conf; systemctl restart nginx
