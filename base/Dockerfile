# Wspólna maszyna dla scenariuszy: Debian z systemd, bez --privileged.
# Pełny debian:13, bo wariant slim wycina strony man.
FROM debian:13
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      systemd systemd-sysv dbus libpam-systemd cron logrotate \
      sudo acl man-db manpages bash-completion less nano vim-tiny file tree \
      procps psmisc lsof strace iproute2 iputils-ping dnsutils curl netcat-openbsd \
      nginx-light python3 tzdata locales \
 && rm -rf /var/lib/apt/lists/*
RUN ln -sf /usr/share/zoneinfo/Europe/Warsaw /etc/localtime \
 && echo Europe/Warsaw > /etc/timezone \
 && useradd -m -s /bin/bash -G adm,systemd-journal dawid \
 && echo 'dawid ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/dawid \
 && chmod 440 /etc/sudoers.d/dawid \
 && mkdir -p /var/log/journal \
 # Kontener nie montuje dysków, a te jednostki tylko psułyby stan systemu.
 && systemctl mask tmp.mount getty@.service console-getty.service systemd-logind.service \
 && systemctl disable nginx
STOPSIGNAL SIGRTMIN+3
CMD ["/sbin/init"]
