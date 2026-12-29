for _ in $(seq 10); do pg_isready -q -h 127.0.0.1 && break; sleep 1; done; cd /
f=$(for x in /var/backups/sklep/*.sql.gz; do gzip -t $x 2>/dev/null && echo $x; done | tail -1)
runuser -u postgres -- psql -c "create role sklep login password 'Zolta-Lampa-41'" -c 'create database sklep owner sklep'
zcat $f | runuser -u postgres -- psql -v ON_ERROR_STOP=1 sklep
