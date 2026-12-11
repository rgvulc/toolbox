docker build --build-arg FORGEJO_UID="$(id -u)" --build-arg FORGEJO_GID="$(id -g)" -t forgejo-fedora .
