# Imagen base compartida por todos los nodos del laboratorio PatiVet.
FROM ubuntu:22.04 AS base

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openssh-server \
        python3 \
        python3-apt \
        sudo \
        cron \
        curl \
        iproute2 \
        procps \
        vim-tiny \
        less \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Usuario de laboratorio con sudo sin contrasena.
RUN useradd --create-home --shell /bin/bash ubuntu \
    && echo 'ubuntu:ubuntu' | chpasswd \
    && echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ubuntu \
    && chmod 0440 /etc/sudoers.d/ubuntu

RUN mkdir -p /home/ubuntu/.ssh /run/sshd \
    && chmod 700 /home/ubuntu/.ssh

# Solo se confia en la clave publica del nodo de control.
COPY ssh/id_ed25519.pub /home/ubuntu/.ssh/authorized_keys
RUN sed -i 's/\r$//' /home/ubuntu/.ssh/authorized_keys \
    && chown -R ubuntu:ubuntu /home/ubuntu/.ssh \
    && chmod 600 /home/ubuntu/.ssh/authorized_keys

COPY ssh/sshd-lab.conf /etc/ssh/sshd_config.d/10-lab.conf
RUN ssh-keygen -A


# ---------------------------------------------------------------------------
FROM base AS node

# Arranca sshd y mantiene vivo el contenedor.
CMD ["/bin/bash", "-c", "mkdir -p /run/sshd && /usr/sbin/sshd && exec tail -f /dev/null"]


# ---------------------------------------------------------------------------
FROM base AS control

RUN apt-get update \
    && apt-get install -y --no-install-recommends openssh-client python3-pip rsync \
    && rm -rf /var/lib/apt/lists/*

# Clave privada y configuracion SSH del nodo de control.
COPY ssh/id_ed25519 /home/ubuntu/.ssh/id_ed25519
COPY ssh/id_ed25519.pub /home/ubuntu/.ssh/id_ed25519.pub
COPY ssh/config /home/ubuntu/.ssh/config
RUN sed -i 's/\r$//' /home/ubuntu/.ssh/id_ed25519.pub /home/ubuntu/.ssh/config \
    && chown ubuntu:ubuntu /home/ubuntu/.ssh/id_ed25519 /home/ubuntu/.ssh/id_ed25519.pub /home/ubuntu/.ssh/config \
    && chmod 600 /home/ubuntu/.ssh/id_ed25519 \
    && chmod 644 /home/ubuntu/.ssh/id_ed25519.pub \
    && chmod 600 /home/ubuntu/.ssh/config

RUN pip3 install --no-cache-dir ansible-core ansible-lint

# Arranque del nodo de control:
#   1. sshd en segundo plano.
#   2. .vault_pass (600) fuera del proyecto, a partir de VAULT_PASS.
#   3. copia del proyecto montado en /mnt/proyecto a /home/ubuntu/proyecto,
#      normalizando permisos (Docker Desktop monta las carpetas de Windows
#      como 777 y Ansible ignora los ansible.cfg de directorios world-writable).
CMD ["/bin/bash", "-c", "mkdir -p /run/sshd && /usr/sbin/sshd && if [ -n \"$VAULT_PASS\" ]; then printf '%s' \"$VAULT_PASS\" > /home/ubuntu/.vault_pass && chown ubuntu:ubuntu /home/ubuntu/.vault_pass && chmod 600 /home/ubuntu/.vault_pass; fi && if [ -d /mnt/proyecto ]; then mkdir -p /home/ubuntu/proyecto && rsync -a --delete --chmod=D755,F644 /mnt/proyecto/ /home/ubuntu/proyecto/ && chown -R ubuntu:ubuntu /home/ubuntu/proyecto; fi && exec tail -f /dev/null"]
