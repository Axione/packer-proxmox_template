# Installs the system of an example in a QEMU virtual machine, with the boot command and the answer file made for Proxmox.
# Used with variables.pkr.hcl, locals.pkr.hcl and secrets.pkr.hcl of the module: only the builder is replaced.
packer {
  required_plugins {
    qemu = {
      source  = "github.com/hashicorp/qemu"
      version = ">= 1.1.4"
    }
  }
}

variable "test_dhcp_ip" {
  description = "Address given by the DHCP server: never the one of the example, to see if the static address is used"
  type        = string
}

source "qemu" "this" {
  ### ISO, boot command and answer file: same values as Proxmox.
  # Not boot_key_interval: the keys are typed over VNC and not through the API of Proxmox, 5ms is too fast
  iso_url      = var.iso_url
  iso_checksum = var.iso_checksum
  boot_wait    = var.boot_wait
  # The address of the host is always 10.0.2.2 for this builder, it is the gateway on the network defined below
  boot_command = [for line in var.boot_command : replace(line, "{{ .HTTPIP }}", var.net_gateway)]
  http_content = local.http_content
  cd_content   = local.unattended_content
  cd_label     = var.unattended_label

  ### Same hardware as Proxmox
  accelerator       = "kvm"
  cpu_model         = var.vm_cpu_type
  cpus              = var.vm_cpu_cores * var.vm_cpu_sockets
  memory            = var.vm_memory
  machine_type      = var.vm_machine_type == "" ? "pc" : var.vm_machine_type
  efi_boot          = var.vm_bios == "ovmf"
  efi_firmware_code = var.vm_bios == "ovmf" ? "/usr/share/OVMF/OVMF_CODE_4M.fd" : null
  efi_firmware_vars = var.vm_bios == "ovmf" ? "/usr/share/OVMF/OVMF_VARS_4M.fd" : null
  disk_interface    = var.disk_type == "scsi" ? "virtio-scsi" : var.disk_type
  disk_size         = var.disk_size
  headless          = true

  ### Network with the addresses of the example. The monitor is used to take screenshots
  qemuargs = [
    ["-netdev", join(",", [
      "user", "id=user.0", "ipv6=off",
      "net=${var.net_ip}/${var.net_netmask}", "host=${var.net_gateway}", "dns=${var.net_dns}", "dhcpstart=${var.test_dhcp_ip}",
      "hostfwd=tcp::{{ .SSHHostPort }}-${var.net_ip}:22"
    ])],
    ["-monitor", "unix:/work/monitor,server=on,wait=off"]
  ]

  ### Connection to the installed system
  communicator     = "ssh"
  ssh_username     = local.ssh_username
  ssh_password     = local.ssh_password
  ssh_timeout      = var.ssh_timeout
  shutdown_command = "sudo -n poweroff"

  output_directory = "/work/output"
  skip_compaction  = true
}

build {
  sources = ["source.qemu.this"]

  provisioner "shell" {
    script          = "${path.root}/facts.py"
    execute_command = "sudo -n python3 {{ .Path }}"
  }

  provisioner "file" {
    direction   = "download"
    source      = "/tmp/facts.json"
    destination = "/work/facts.json"
  }
}
