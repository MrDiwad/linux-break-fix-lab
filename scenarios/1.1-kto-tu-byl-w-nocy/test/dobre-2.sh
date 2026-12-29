python3 - <<'X'
import re, collections as c
R = lambda p: open(p).read().splitlines()
s = [l for l in R("/var/log/auth.log.1") if l[11:13] >= "22"] + [l for l in R("/var/log/auth.log") if l[11:13] < "06"]
H = lambda l: l.split("[")[1][12:14]
w = [l for l in R("/var/log/nginx/access.log.1") if H(l) >= "22"] + [l for l in R("/var/log/nginx/access.log") if H(l) < "06"]
ip, n = c.Counter(re.search(r"from (\S+)", l)[1] for l in s if "Failed password" in l).most_common(1)[0]
k = [re.search(r"for (\S+) from", l)[1] for l in s if "Accepted" in l][0]
p = c.Counter(l.split()[6] for l in w if l.split()[8] == "404").most_common(1)[0][0]
open("/home/dawid/raport.txt", "w").write(f"ssh_ip:{ip}\nssh_proby:{n}\nssh_konto:{k}\nwww_404:{p}\nwww_adresy:{len({l.split()[0] for l in w})}\n")
X
