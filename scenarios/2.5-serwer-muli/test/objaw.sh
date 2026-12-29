sleep 1; u() { sed -n 's/^usage_usec //p' /sys/fs/cgroup/cpu.stat; }; a=$(u); sleep 3; b=$(u); [ $(( (b - a) / 30000 )) -gt 70 ]
