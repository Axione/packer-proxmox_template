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

## Answer files

The preseed, kickstart, user-data or autounattend file is a template, given on a CD or over HTTP:

    # On a CD: the VM does not need to reach the computer which runs Packer
    unattended_content = {
      "ks10.cfg" = { template = "../packer-unattended_distrib_files/linux/rocky/ks.pkrtpl" }
    }
    major_version = "10"
    unattended_label = "Unattended CD"   # default value, Ubuntu needs cidata

    # Over HTTP
    http_content = {
      "/preseed.cfg" = { template = "../packer-unattended_distrib_files/linux/debian/preseed.pkrtpl" }
    }

For Debian on a CD, the boot command mounts it with its label: set `unattended_label = "preseed"` to use the one of the documentation below.

The template receives these variables:

| Variables | Use |
| --- | --- |
| `net_ip`, `net_netmask`, `net_gateway`, `net_dns` | address during the installation, DHCP when they are empty |
| `internet_install`, `http_proxy` | packages from the Internet, or only from the ISO |
| `root_password`, `ssh_username`, `ssh_password`, `winrm_username`, `winrm_password` | accounts |
| `timezone`, `locales`, `keyboard_layout` | language of the system |
| `disk_name`, `disk_boot_size`, `disk_swap_size`, `filesystem_type` | partitions |
| `vm_name`, `major_version`, `firmware`, `kernel_uek` | system to install |

Each file can receive others, or replace these ones, with `vars`:

    http_content = {
      "/ks.cfg" = { template = "my-ks.pkrtpl", vars = { ntp_server = "10.0.0.1" } }
    }

The [README of packer-unattended_distrib_files](https://github.com/lotusnoir/packer-unattended_distrib_files) lists the files, the variables
that each of them really uses, and an example for each system and use case.
The two modules must be updated together.

## Tests

These scenarios install the system of an example in a QEMU virtual machine, from the real ISO: the boot command is typed,
the installer reads the answer file, the VM reboots and Packer connects to it on its static address.
They take about 10 minutes:

    molecule test -s debian13_install   # exemples/debian13.pkrvars.hcl, preseed over HTTP
    molecule test -s rocky10_install    # exemples/rocky10.pkrvars.hcl, kickstart on a CD

What is checked: the version, the addresses, the disk and its filesystem, the timezone, the keyboard, sudo without password,
the failed services, the media used by the installer, and that nothing remains of it on the system.

What is not: the calls to the API of Proxmox (creation of the VM, storage, conversion to a template) and the Ansible playbook.

They need docker, molecule with its docker driver, packer, `/dev/kvm`, 4 GB of memory for each scenario, an access to the
internet and the `packer-unattended_distrib_files` module cloned next to this one. QEMU runs in a container, nothing is installed
on the computer. The ISO files are kept in the docker volume `packer-install-cache`, shared with `packer-vsphere_template`.

When the installation fails, the last screen of the VM is saved in `/tmp/proxmox-install-<example>.png`: this is often the only
place where the installer shows its error.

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
