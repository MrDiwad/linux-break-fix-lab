python3 - <<'X'
import os, pathlib
f = [p for p in pathlib.Path("/srv/firma").rglob("*") if p.is_file()]
db = [p for p in f if b"db-07" in p.read_bytes()][0]
u = [p for p in f if p.name == "umowa.txt"][0]
open("/home/dawid/raport.txt", "w").write(f"plik_db:{db}\nnajwiekszy:{max(f, key=lambda p: p.stat().st_size)}\nile_log:{sum(p.name.endswith('.log') for p in f)}\nwlasciciel:{u.owner()}\n")
X
