# HHF Caddy
Rootless Caddy from verified source. Build with `docker build -f arch.dockerfile --build-arg BASE_IMAGE=<approved distroless digest> --build-arg GO_IMAGE=<approved Go digest> -t hhf-caddy:local .`. Run on port 8080, with config /caddy/etc/default.json and data /caddy/var. See PROVENANCE.md for exact sources. Local acceptance: `bash tests/smoke.sh hhf-caddy:local`.
