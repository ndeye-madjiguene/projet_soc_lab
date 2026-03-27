FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ARG SSH_PASSWORD=changeme

RUN apt-get update \
  && apt-get install -y openssh-server sudo passwd \
  && mkdir /var/run/sshd \
  && echo "root:${SSH_PASSWORD}" | chpasswd \
  && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config \
  && sed -i 's/PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config || true \
  && echo "UseDNS no" >> /etc/ssh/sshd_config \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

EXPOSE 22
CMD ["/usr/sbin/sshd","-D"]
