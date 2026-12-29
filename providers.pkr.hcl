packer {
  required_version = ">= 1.16.3" # optional() in the types of the variables: refused by 1.14.3
  required_plugins {
    proxmox = {
      source  = "github.com/hashicorp/proxmox"
      version = ">= 1.2.4"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = ">= 1.1.6"
    }
  }
}
