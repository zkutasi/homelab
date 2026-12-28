terraform {
  required_version = "~> 1.12"
  required_providers {
    example = {
      source  = "example/example"
      version = "1.4.2"
    }
  }
}

locals {
  # renovate: datasource=custom.ubuntu-cloud-images depName=com.ubuntu.cloud:server:24.04:amd64
  ubuntu_release  = "20261017"
  ubuntu_checksum = "04e8f2460000000000000000000000000000000000000000000000000000beef"
  # renovate: datasource=github-releases depName=example/tool
  tool_version = "2.0.1"
}
