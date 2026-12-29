# packer-proxmox_template

<https://developer.hashicorp.com/packer/integrations/hashicorp/proxmox/latest/components/builder/iso>

## Install packer on linux mint

    sudo apt install gpg
    wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com focal main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
    sudo apt update && sudo apt install packer

## Create a template

    packer init .
    packer build -var-file=exemples/debian13.pkrvars.hcl .

The examples read the answer files of the
[packer-unattended_distrib_files](https://github.com/lotusnoir/packer-unattended_distrib_files) module, cloned next to this one.

## Secrets

By default (`secrets_method = "plain"`), the credentials are read in the variables.

With `secrets_method = "vault"`, these variables contain the name of the key in Vault, and not the value:

| Path in Vault | Variables |
| --- | --- |
| `<vault_kv_path>/proxmox` | `proxmox_host`, `proxmox_username`, `proxmox_password`, `proxmox_token` |
| `<vault_kv_path>/ssh` | `root_password`, `ssh_username`, `ssh_password`, `winrm_username`, `winrm_password` |

The [vault](https://developer.hashicorp.com/packer/docs/templates/hcl_templates/functions/contextual/vault) function needs:

    export VAULT_TOKEN=xxxxxxxxxxxxxxxxxxxxxx
    export VAULT_ADDR=https://vault.exemple.fr
