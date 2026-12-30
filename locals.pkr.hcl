locals {
  # Variables given to all the answer files, "vars" of each file replaces them
  answer_file_variables = {
    vm_name          = var.vm_name
    internet_install = var.internet_install
    filesystem_type  = var.filesystem_type
    root_password    = local.root_password
    ssh_username     = local.ssh_username
    winrm_username   = local.winrm_username
    winrm_password   = local.winrm_password
    net_ip           = var.net_ip
    net_gateway      = var.net_gateway
    net_netmask      = var.net_netmask
    net_dns          = var.net_dns
    timezone         = var.timezone
    locales          = var.locales
    keyboard_layout  = var.keyboard_layout
    disk_swap_size   = var.disk_swap_size
    disk_boot_size   = var.disk_boot_size
    disk_name        = var.disk_name
    http_proxy       = var.http_proxy
    major_version    = var.major_version
    kernel_uek       = var.kernel_uek
    firmware         = var.vm_bios == "ovmf" ? "efi" : "bios"
  }

  # The user-data file of Ubuntu needs the hash of the password
  http_content = {
    for name, file in var.http_content : name => templatefile(file.template, merge(
      local.answer_file_variables,
      { ssh_password = basename(name) == "user-data" ? bcrypt(local.ssh_password) : local.ssh_password },
      file.vars
    ))
  }
  unattended_content = {
    for name, file in var.unattended_content : name => templatefile(file.template, merge(
      local.answer_file_variables,
      { ssh_password = basename(name) == "user-data" ? bcrypt(local.ssh_password) : local.ssh_password },
      file.vars
    ))
  }

  unattended_as_cd = length(var.unattended_content) == 0 ? [] : [{
    type    = "sata"
    index   = 3 + length(var.unattended_content)
    files   = null
    content = local.unattended_content
    label   = var.unattended_label
  }]
}
