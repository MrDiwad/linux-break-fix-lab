for _ in $(seq 20); do curl -s -m 1 http://localhost:8070/ >/dev/null; [ $? != 7 ] && break; sleep 0.5; done
python3 - <<'X'
import datetime as d, os, random, shutil, time
b = "/srv/archiwum"; r = random.Random(7)
for i in range(24):
    t = d.datetime.now().replace(hour=8, minute=0, second=0, microsecond=0) - d.timedelta(days=30 - i, minutes=-r.randrange(480))
    p = f"{b}/skany/skan-{t:%Y%m%d-%H%M%S}-{r.randrange(10**6):06d}.pdf"
    with open(p, "wb") as f: f.write(b"%PDF-1.4 klient\n" + r.randbytes(400_000))
    shutil.chown(p, "skaner", "skaner"); os.utime(p, (t.timestamp(),) * 2)
line = f"{d.datetime.now():%F %T} DEBUG odczyt czujnika podajnika: brak papieru, ponawiam\n".encode() * 500
fd = os.open(f"{b}/log/skaner.log", os.O_WRONLY | os.O_APPEND)
try:
    while True: os.write(fd, line)
except OSError: pass
os.close(fd); os.unlink(f"{b}/log/skaner.log")
y = (time.time() - 26 * 3600) // 60 * 60
for p in (f"{b}/log", f"{b}/skany", b): os.utime(p, (y, y))
X
