#!/bin/sh
set -eu
image="${1:?image required}"
id=$(docker run -d --network none --read-only --tmpfs /caddy/backup:uid=1000,gid=1000 --security-opt no-new-privileges "$image")
trap 'docker rm -f -v "$id" >/dev/null' EXIT
[ "$(docker image inspect --format '{{.Config.User}}' "$image")" = "1000:1000" ]
docker run --rm --network none "$image" version | grep -F v2.11.9
docker run --rm --network none "$image" validate --config /caddy/etc/default.json
for i in $(seq 1 30); do
  if docker exec "$id" /usr/local/bin/localhealth http://127.0.0.1:3000/ && docker exec "$id" /usr/local/bin/localhealth http://127.0.0.1:8080/; then exit 0; fi
  sleep 1
done
docker logs "$id"
exit 1
