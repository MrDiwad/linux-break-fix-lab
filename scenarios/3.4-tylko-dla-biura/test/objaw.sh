b() { runuser -u dawid -- ssh -o BatchMode=yes -o ConnectTimeout=5 biuro-01 "$@" 2>/dev/null; }
sleep 1
runuser -u dawid -- ssh -o BatchMode=yes obcy-01 curl -s -m 3 http://panel-02:9090/ 2>/dev/null | grep -q Panel
