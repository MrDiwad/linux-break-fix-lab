printf 'server {\n listen 80 default_server;\n root /var/www/firma;\n location / { try_files $uri $uri.html $uri/ =404; }\n}\n' > /etc/nginx/sites-available/firma
systemctl restart nginx
