terraform {
  required_providers {
    # https://github.com/kreuzwerker/terraform-provider-docker
    docker = {
      source  = "registry.opentofu.org/kreuzwerker/docker"
      version = "~> 3.9.0"
    }
    onepassword = {
      source  = "1Password/onepassword"
      version = "2.2.1"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.19.0"
    }
  }
}
