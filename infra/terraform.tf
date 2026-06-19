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
  backend "s3" {
    endpoints = {
      s3 = "https://fsn1.your-objectstorage.com"
    }
    region                      = "fsn1"
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    use_path_style              = true
  }
}
