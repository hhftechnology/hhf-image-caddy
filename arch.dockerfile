# Adapted from 11notes/docker-caddy (MIT); see LICENSE and PROVENANCE.md.
ARG BASE_IMAGE
ARG GO_IMAGE
FROM ${GO_IMAGE} AS build
USER 0
WORKDIR /src
ADD --checksum=sha256:7b8de20699ec38a43c97d70dd5347ed8e19d3db96d0c9d76ded020f018cb6e5e https://codeload.github.com/caddyserver/caddy/tar.gz/0d98caea58f794f88e709b1bef2880996a471bca /tmp/caddy.tar.gz
RUN set -eux; tar -xzf /tmp/caddy.tar.gz --strip-components=1 -C /src; CGO_ENABLED=0 GOTOOLCHAIN=local go build -mod=readonly -trimpath -ldflags='-s -w -X github.com/caddyserver/caddy/v2.CustomVersion=v2.11.9' -o /out/caddy ./cmd/caddy; /out/caddy version | grep -F v2.11.9
COPY build/health.go /tmp/health.go
RUN CGO_ENABLED=0 GOTOOLCHAIN=local go build -trimpath -ldflags='-s -w' -o /out/health /tmp/health.go
RUN mkdir -p /out/fs/caddy/etc /out/fs/caddy/var /out/fs/caddy/backup /out/licenses; cp LICENSE /out/licenses/Caddy-LICENSE; if [ -f NOTICE ]; then cp NOTICE /out/licenses/Caddy-NOTICE; fi

FROM ${BASE_IMAGE}
LABEL org.opencontainers.image.title="HHF Caddy" org.opencontainers.image.version="2.11.9" org.opencontainers.image.licenses="Apache-2.0 AND MIT"
ENV APP_IMAGE=hhftechnology/caddy APP_NAME=caddy APP_VERSION=2.11.9 APP_ROOT=/caddy XDG_CONFIG_HOME=/caddy/backup
COPY --from=build /out/caddy /usr/local/bin/caddy
COPY --from=build /out/health /usr/local/bin/localhealth
COPY --from=build /out/licenses /usr/share/licenses/caddy
COPY --from=build --chown=1000:1000 /out/fs/ /
COPY --chown=1000:1000 rootfs/ /
COPY LICENSE /usr/share/licenses/hhf-caddy/LICENSE
VOLUME ["/caddy/etc","/caddy/var"]
EXPOSE 8080
HEALTHCHECK --interval=5s --timeout=2s --start-period=5s CMD ["/usr/local/bin/localhealth","http://127.0.0.1:3000/"]
USER 1000:1000
ENTRYPOINT ["/usr/local/bin/caddy"]
CMD ["run","--config","/caddy/etc/default.json"]
