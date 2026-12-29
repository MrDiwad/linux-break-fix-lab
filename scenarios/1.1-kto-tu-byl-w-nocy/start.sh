python3 - <<'X'
import datetime as d, os, random, shutil
r = random.Random(41)
today = d.datetime.now().replace(hour=0, minute=0, second=0, microsecond=0)
def at(h, m=None):  # godziny względem dzisiejszej północy
    return today + d.timedelta(hours=h, minutes=r.randrange(60) if m is None else m, seconds=r.randrange(60))
night = lambda: today + d.timedelta(seconds=r.randrange(-2 * 3600 + 5, 6 * 3600 - 5))
day = lambda: today + d.timedelta(seconds=r.randrange(-15 * 3600, -2 * 3600 - 60))
ssh, web = [], []
pid = lambda: r.randrange(800, 32000)
port = lambda: r.randrange(30000, 61000)
def fail(t, ip, user, invalid=False):
    ssh.append((t, f"sshd-session[{pid()}]: Failed password for {'invalid user ' if invalid else ''}{user} from {ip} port {port()} ssh2"))
names = ["admin", "test", "oracle", "ubuntu", "git", "postgres", "user"]
for _ in range(187): fail(night(), "203.0.113.77", *r.choice([("root",), *[(n, True) for n in names]]))
for _ in range(121): fail(night(), "198.51.100.23", "root")
for _ in range(64): fail(night(), "192.0.2.140", r.choice(names), True)
for _ in range(260): fail(day(), "198.51.100.23", "root")
for _ in range(90):
    ssh.append((night(), f"sshd-session[{pid()}]: Connection closed by 198.51.100.23 port {port()} [preauth]"))
for t, u in [(at(-13), "kuba"), (at(-9), "dawid"), (at(-12), "kuba")]:
    ssh.append((t, f"sshd-session[{pid()}]: Accepted publickey for {u} from 10.20.0.15 port {port()} ssh2: ED25519 SHA256:q0kZb0Yv1xkq3oT8Hn5c2mV7rWjL4sUe9pXaDfGhIjk"))
for _ in range(4): fail(at(3, 11), "192.0.2.61", "backup")
ssh.append((at(3, 14), f"sshd-session[{pid()}]: Accepted password for backup from 192.0.2.61 port {port()} ssh2"))
for h in range(-14, 6):
    ssh.append((at(h, 17), f"CRON[{pid()}]: pam_unix(cron:session): session opened for user root(uid=0) by root(uid=0)"))
def hit(t, ip, path, code):
    web.append((t, f'{ip} - - [{t:%d/%b/%Y:%H:%M:%S} +0100] "GET {path} HTTP/1.1" {code} {r.randrange(150, 9000)} "-" "{r.choice(["Mozilla/5.0 (X11; Linux x86_64)", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)", "curl/8.5.0", "python-requests/2.32"])}"'))
good = ["/", "/oferta", "/kontakt", "/css/site.css", "/img/logo.svg"]
guests = [f"198.18.{i % 7}.{i + 10}" for i in range(38)]
for ip in guests:
    for _ in range(r.randrange(2, 9)): hit(night(), ip, r.choice(good), 200)
for _ in range(73): hit(night(), r.choice(guests), "/wp-login.php", 404)
for _ in range(52): hit(night(), r.choice(guests), "/.env", 404)
for _ in range(95): hit(night(), r.choice(guests), "/stary-cennik", 301)
for _ in range(140): hit(day(), f"198.18.9.{r.randrange(1, 90)}", "/.env", 404)
for _ in range(300): hit(day(), f"198.18.9.{r.randrange(1, 90)}", r.choice(good), 200)
def write(path, rows, fmt):
    rows.sort(key=lambda x: x[0])
    for name, part, stamp in [(path + ".1", [x for x in rows if x[0] < today], today), (path, [x for x in rows if x[0] >= today], today + d.timedelta(hours=5, minutes=59))]:
        with open(name, "w") as f: f.writelines(fmt(x) + "\n" for x in part)
        shutil.chown(name, "root", "adm"); os.chmod(name, 0o640); os.utime(name, (stamp.timestamp(),) * 2)
write("/var/log/auth.log", ssh, lambda x: f"{x[0]:%Y-%m-%dT%H:%M:%S}+01:00 brama-01 {x[1]}")
write("/var/log/nginx/access.log", web, lambda x: x[1])
X
