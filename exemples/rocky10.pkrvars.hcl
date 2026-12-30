#----------------------------------------------------------------------------------
# Variable definition file to build the Rocky Linux 10 image (kickstart read on a CD)
#----------------------------------------------------------------------------------
# https://download.rockylinux.org/pub/rocky/10.3/isos/x86_64/

### Hypervisor
proxmox_host     = "192.168.51.1:8006"
proxmox_skip_tls = true
proxmox_node     = "geekom"
proxmox_username = "packer@pve"
proxmox_password = "packer"

### Boot ISO
iso_download     = true
iso_storage_pool = "local"
iso_url          = "https://download.rockylinux.org/pub/rocky/10.3/isos/x86_64/Rocky-10.3-x86_64-boot.iso"
iso_checksum     = "3018fdb8c0a648dbf3e13798b9afadae4f739b79d817b05d20277cfcb2dd7ada"

### VM, EFI
vm_name         = "template-linux-rocky-10"
vm_memory       = 4096
vm_cpu_cores    = 2
vm_bios         = "ovmf"
vm_machine_type = "q35"
efi_config      = [{ efi_storage_pool = "local-lvm" }]
tags            = ["rocky-10", "template"]

### Disk
disk_storage_pool = "local-lvm"
disk_size         = "20G"
disk_discard      = true
disk_ssd          = true

### Installation
boot_command = [
  "e<wait>",
  "<down><down><end>",
  " inst.ks=cdrom:/ks10.cfg inst.text",
  "<f10>"
]
unattended_content = {
  "ks10.cfg" = { template = "../packer-unattended_distrib_files/linux/rocky/ks.pkrtpl" }
}
major_version   = "10"
root_password   = "strongpass"
ssh_username    = "ansible"
ssh_password    = "strongpass"
net_ip          = "192.168.49.34"
net_gateway     = "192.168.48.1"
net_netmask     = "255.255.252.0"
net_dns         = "1.1.1.1"
timezone        = "Europe/Paris"
keyboard_layout = "fr"
disk_boot_size  = 1024
disk_swap_size  = 4096

### Connection: the answer file does not install the QEMU agent, so Packer needs the IP address
qemu_agent = false
ssh_host   = "192.168.49.34"

### Provisionning Ansible
ansible_path   = "exemples/ansible"
ansible_groups = ["os_rocky10", "groups_packer_build"]
