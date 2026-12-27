# The bats image with the static tools the tested scripts call: promtool, which checks the textfile collectors'
# outputs, sops, age, yq and kustomize, and for the Kubernetes render, which runs the deploy wrappers in it, helm,
# kubectl and kubeconform, GNU xargs (its -L), git (remote Kustomize bases, upstream clones) and openssl (certificates
# a wrapper generates). Their versions are pins in _tests/test-images.sh.
ARG BATS_VERSION
ARG PROMETHEUS_VERSION
FROM quay.io/prometheus/prometheus:${PROMETHEUS_VERSION} AS prometheus
FROM bats/bats:${BATS_VERSION}
ARG SOPS_VERSION
ARG AGE_VERSION
ARG YQ_VERSION
ARG KUSTOMIZE_VERSION
ARG HELM_VERSION
ARG KUBECTL_VERSION
ARG KUBECONFORM_VERSION
COPY --from=prometheus /bin/promtool /usr/local/bin/promtool
RUN wget -q -O /usr/local/bin/sops \
      "https://github.com/getsops/sops/releases/download/v${SOPS_VERSION}/sops-v${SOPS_VERSION}.linux.amd64" \
 && wget -q -O /usr/local/bin/yq "https://github.com/mikefarah/yq/releases/download/v${YQ_VERSION}/yq_linux_amd64" \
 && wget -q -O - "https://github.com/FiloSottile/age/releases/download/v${AGE_VERSION}/age-v${AGE_VERSION}-linux-amd64.tar.gz" \
      | tar -xz -C /usr/local/bin --strip-components=1 age/age age/age-keygen \
 && wget -q -O - "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize/v${KUSTOMIZE_VERSION}/kustomize_v${KUSTOMIZE_VERSION}_linux_amd64.tar.gz" \
      | tar -xz -C /usr/local/bin kustomize \
 && wget -q -O - "https://get.helm.sh/helm-v${HELM_VERSION}-linux-amd64.tar.gz" \
      | tar -xz -C /usr/local/bin --strip-components=1 linux-amd64/helm \
 && wget -q -O /usr/local/bin/kubectl "https://dl.k8s.io/release/v${KUBECTL_VERSION}/bin/linux/amd64/kubectl" \
 && wget -q -O - "https://github.com/yannh/kubeconform/releases/download/v${KUBECONFORM_VERSION}/kubeconform-linux-amd64.tar.gz" \
      | tar -xz -C /usr/local/bin kubeconform \
 && chmod 0755 /usr/local/bin/sops /usr/local/bin/yq /usr/local/bin/kubectl \
 && apk add --no-cache -q findutils git openssl
