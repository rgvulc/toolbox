FROM fedora:45

RUN dnf install -y forgejo git \
    && dnf clean all \
    && mkdir -p /data/custom \
    && chown -R forgejo:forgejo /data

ENV HOME=/data \
    FORGEJO_WORK_DIR=/data \
    FORGEJO_CUSTOM=/data/custom

WORKDIR /data
EXPOSE 3000

USER forgejo
CMD ["forgejo", "web", "--config", "/data/custom/app.ini"]