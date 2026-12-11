FROM fedora:45

ARG FORGEJO_UID
ARG FORGEJO_GID
# Below line will fail if args are not explictly passed in
RUN test -n "$FORGEJO_UID" && test -n "$FORGEJO_GID"

RUN dnf install -y forgejo git \
    && dnf clean all \
    && groupmod -g "${FORGEJO_GID}" forgejo \
    && usermod -u "${FORGEJO_UID}" -g "${FORGEJO_GID}" forgejo \
    && mkdir -p /data/custom \
    && chown -R forgejo:forgejo /data

ENV HOME=/data \
    FORGEJO_WORK_DIR=/data \
    FORGEJO_CUSTOM=/data/custom

WORKDIR /data
EXPOSE 3000

USER forgejo
CMD ["forgejo", "web", "--config", "/data/custom/app.ini"]