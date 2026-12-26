# The bats image with promtool, which checks the textfile collectors' outputs; both versions come from _tests/run.sh
ARG BATS_VERSION
ARG PROMETHEUS_VERSION
FROM quay.io/prometheus/prometheus:${PROMETHEUS_VERSION} AS prometheus
FROM bats/bats:${BATS_VERSION}
COPY --from=prometheus /bin/promtool /usr/local/bin/promtool
