for _ in $(seq 10); do pg_isready -q -h 127.0.0.1 && break; sleep 1; done; cd /
f=$(ls /var/backups/sklep/*.sql.gz | tail -2 | head -1)
runuser -u postgres -- createuser sklep; runuser -u postgres -- createdb -O sklep sklep
runuser -u postgres -- psql -c "alter user sklep password 'Zolta-Lampa-41'"
export PGPASSWORD=Zolta-Lampa-41; gunzip -c $f | psql -h 127.0.0.1 -U sklep sklep
