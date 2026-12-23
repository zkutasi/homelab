# Ubuntu for most targets, Debian for the scenarios of the Debian-only hosts (molecule.sh passes it)
ARG BASE_IMAGE=ubuntu:24.04
FROM ${BASE_IMAGE} AS base
RUN apt-get update \
 && apt-get install -y --no-install-recommends systemd systemd-sysv python3 python3-apt python3-cryptography gnupg sudo unzip p7zip-full openssh-client dnsmasq-base pipx \
 && apt-get clean && rm -rf /var/lib/apt/lists/*
# The deploying user, like on the hosts: a normal user with passwordless sudo
RUN useradd --create-home --shell /bin/bash tester \
 && echo 'tester ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/tester \
 && chmod 0440 /etc/sudoers.d/tester
# Ansible's temporary folder for become, which the hosts have from earlier runs (Ansible warns when it creates it)
RUN install -d -m 0700 /root/.ansible /root/.ansible/tmp
# pipx the way the hosts get it (basics/setup-python.yaml): Ubuntu's, then a current one installed by pipx itself
# into the user's ~/.local/bin, as Ubuntu's is too old for version pins
RUN runuser -u tester -- sh -c 'cd \
 && python3 -m venv /tmp/bootstrap \
 && /tmp/bootstrap/bin/pip install --no-cache-dir pipx \
 && /tmp/bootstrap/bin/pipx install pipx \
 && rm -rf /tmp/bootstrap ~/.cache'
# No console logins: privileged scenarios see the host's /dev/tty*, and a getty there hangs up the host's console
RUN systemctl mask getty@.service serial-getty@.service console-getty.service getty.target
STOPSIGNAL SIGRTMIN+3
CMD ["/lib/systemd/systemd"]

# The docker-compose scenarios: Docker from its own repository like on the hosts, busybox for an offline test image
FROM base AS docker
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl \
 && . /etc/os-release \
 && install -m 0755 -d /etc/apt/keyrings \
 && curl -fsSL "https://download.docker.com/linux/${ID}/gpg" -o /etc/apt/keyrings/docker.asc \
 && echo "deb [signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/${ID} ${VERSION_CODENAME} stable" \
    > /etc/apt/sources.list.d/docker.list \
 && apt-get update \
 && apt-get install -y docker-ce busybox-static \
 && apt-get clean && rm -rf /var/lib/apt/lists/*
