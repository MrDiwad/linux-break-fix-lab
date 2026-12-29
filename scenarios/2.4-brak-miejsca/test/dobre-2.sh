p=$(systemctl show -p MainPID --value skaner)
for f in /proc/$p/fd/*; do case "$(readlink "$f")" in *skaner.log*deleted*) truncate -s 0 "$f";; esac; done
