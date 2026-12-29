set -e
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq && apt-get install -y -qq --no-install-recommends postgresql >/dev/null && rm -rf /var/lib/apt/lists/*

v=$(ls /etc/postgresql); pg_ctlcluster "$v" main start
q() { runuser -u postgres -- psql -v ON_ERROR_STOP=1 -q "$@"; }
b=/var/backups/sklep; mkdir -p $b /etc/sklep
cd /tmp
q -c "create role sklep login password 'x'" -c 'create database sklep owner sklep'
q -d sklep <<'X'
set role sklep;
create table klienci (id serial primary key, nazwa text not null, miasto text not null);
create table zamowienia (id serial primary key, klient_id int not null references klienci, kwota numeric(10,2) not null, dzien date not null);
create table pozycje (id serial primary key, zamowienie_id int not null references zamowienia, towar text not null, sztuk int not null);
insert into klienci (nazwa, miasto) select 'Klient ' || i, (array['Gdynia','Opole','Lublin'])[1 + i % 3] from generate_series(1, 118) i;
insert into zamowienia (klient_id, kwota, dzien) select 1 + i % 118, i * 7.35, date '2026-01-01' + i % 340 from generate_series(1, 431) i;
insert into pozycje (zamowienie_id, towar, sztuk) select 1 + i % 431, 'towar ' || md5(i::text), 1 + i % 9 from generate_series(1, 1290) i;
X
dump() {
  runuser -u postgres -- pg_dump sklep | gzip > $b/sklep-$1.sql.gz
  for t in klienci zamowienia pozycje; do echo "$t: $(q -d sklep -Atc "select count(*) from $t")"; done > $b/sklep-$1.txt
}
D1=$(date -d '-3 days' +%F); D2=$(date -d '-2 days' +%F); D3=$(date -d '-1 day' +%F)
dump "$D1"
q -d sklep -c "insert into zamowienia (klient_id, kwota, dzien) select i, 99, date '2026-12-20' from generate_series(1, 12) i" -c "insert into pozycje (zamowienie_id, towar, sztuk) select 431 + i, 'paleta', 2 from generate_series(1, 12) i"
dump "$D2"
q -d sklep -c "insert into klienci (nazwa, miasto) values ('Klient 119', 'Radom')"
dump "$D3"
s=$(stat -c %s $b/sklep-$D3.sql.gz); truncate -s $((s * 6 / 10)) $b/sklep-$D3.sql.gz
q -c 'drop database sklep' -c 'drop role sklep'
pg_ctlcluster "$v" main stop
printf 'DB_HOST=127.0.0.1\nDB_NAME=sklep\nDB_USER=sklep\nDB_PASSWORD=Zolta-Lampa-41\n' > /etc/sklep/db.env
systemctl enable postgresql
rm -rf /tmp/*
old=$(date -d '-5 days 13:3' '+%F %T')
find /etc /opt /srv /home /usr/local /var/www /var/lib /var/backups -newer /etc/timezone -exec touch -h -d "$old" {} + 2>/dev/null || true
for x in $D1 $D2 $D3; do touch -d "$x 02:00" $b/sklep-$x.*; done
