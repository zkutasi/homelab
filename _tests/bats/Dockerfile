# The bats image with the static tools the tested scripts call: promtool, which checks the textfile collectors'
# outputs, and sops, age, yq and kustomize. Their versions are pins in _tests/run.sh.
ARG BATS_VERSION
ARG PROMETHEUS_VERSION
FROM quay.io/prometheus/prometheus:${PROMETHEUS_VERSION} AS prometheus
FROM bats/bats:${BATS_VERSION}
ARG SOPS_VERSION
ARG AGE_VERSION
ARG YQ_VERSION
ARG KUSTOMIZE_VERSION
COPY --from=prometheus /bin/promtool /usr/local/bin/promtool
RUN wget -q -O /usr/local/bin/sops \
      "https://github.com/getsops/sops/releases/download/v${SOPS_VERSION}/sops-v${SOPS_VERSION}.linux.amd64" \
 && wget -q -O /usr/local/bin/yq "https://github.com/mikefarah/yq/releases/download/v${YQ_VERSION}/yq_linux_amd64" \
 && wget -q -O - "https://github.com/FiloSottile/age/releases/download/v${AGE_VERSION}/age-v${AGE_VERSION}-linux-amd64.tar.gz" \
      | tar -xz -C /usr/local/bin --strip-components=1 age/age age/age-keygen \
 && wget -q -O - "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize/v${KUSTOMIZE_VERSION}/kustomize_v${KUSTOMIZE_VERSION}_linux_amd64.tar.gz" \
      | tar -xz -C /usr/local/bin kustomize \
 && chmod 0755 /usr/local/bin/sops /usr/local/bin/yq
