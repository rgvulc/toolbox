docker run -d \
      --name forgejo \
      -p 127.0.0.1:3000:3000 \
      --mount type=volume,source=forgejo-data,target=/data \
      --restart unless-stopped \
      forgejo-fedora:latest