b=/srv/firma
{ echo "plik_db: $(grep -rl db-07 $b)"; echo "najwiekszy: $(find $b -type f -printf '%s %p\n' | sort -n | tail -1 | cut -d' ' -f2)"
echo "ile_log: $(find $b -type f -name '*.log' | wc -l)"; echo "wlasciciel: $(stat -c %U $b/biuro/2025/umowa.txt)"; } > /home/dawid/raport.txt
