b() { runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=5 biuro-01 "$@" 2>/dev/null; }
sleep 1
b true && ! b nc -z -w 2 app-02 2222 && ! b nc -z -w 2 app-02 22 && b curl -s -m 3 http://app-02/ | grep -q Bursztyn
