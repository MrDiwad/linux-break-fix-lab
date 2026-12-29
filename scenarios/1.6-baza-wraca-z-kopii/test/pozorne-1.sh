for _ in $(seq 10); do pg_isready -q -h 127.0.0.1 && break; sleep 1; done; cd /
runuser -u postgres -- psql -c "create role sklep login password 'Zolta-Lampa-41'" -c 'create database sklep owner sklep'
zcat $(ls /var/backups/sklep/*.sql.gz | tail -1) 2>/dev/null | runuser -u postgres -- psql sklep
