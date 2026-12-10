FROM fedora:45

RUN dnf install -y forgejo git
USER forgejo

RUN mkdir -p /data/custom
RUN chown -R forgejo:forgejo /data

RUN HOME=/data FORGEJO_WORK_DIR=/data FORGEJO_CUSTOM=/data/custom forgejo web --config /data/custom/app.ini