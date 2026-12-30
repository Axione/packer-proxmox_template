#################################################
### hypervisor variables
#################################################
variable "proxmox_host" {
  description = "Address of the Proxmox API: name or IP address, with the port."
  type        = string
}
variable "proxmox_username" {
  description = "Username when authenticating to Proxmox, including the realm"
  type        = string
}
variable "proxmox_password" {
  description = "Password for the user."
  type        = string
  sensitive   = true
  default     = null
}
variable "proxmox_token" {
  description = "Token for authenticating API calls. This allows the API client to work with API tokens instead of user passwords. "
  type        = string
  sensitive   = true
  default     = null
}
variable "proxmox_skip_tls" {
  description = "Skip validating the certificate."
  type        = bool
  default     = false
}
variable "proxmox_node" {
  description = "Which node in the Proxmox cluster to start the virtual machine on during creation."
  type        = string
}
variable "proxmox_pool" {
  description = "Name of resource pool to create virtual machine in."
  type        = string
  default     = null
}


#################################################
### Boot Iso variables
#################################################
variable "iso_type" {
  description = "Bus of the ISO: ide, sata or scsi. Plugin default: ide."
  type        = string
  default     = null
}
variable "iso_index" {
  description = "Index of the ISO on its bus. Plugin default: the first free one."
  type        = number
  default     = null
}
variable "iso_download" {
  description = "Wether to download from iso_url or use the existing iso_file in the iso_storage_pool."
  type        = bool
  default     = false
}
variable "iso_file" {
  description = "Name of the iso file"
  type        = string
  default     = null
}
variable "iso_storage_pool" {
  description = "Proxmox storage pool onto which to upload the ISO file."
  type        = string
  default     = null
}
variable "iso_target_path" {
  description = "The path where the iso should be saved after download. By default will go in the packer cache, with a hash of the original filename and checksum as its name."
  type        = string
  default     = null
}
variable "iso_target_extension" {
  description = "Extension of the ISO saved locally. Plugin default: iso."
  type        = string
  default     = null
}
variable "iso_download_pve" {
  description = "Download the specified `iso_url` directly from the PVE node."
  type        = bool
  default     = false
}
variable "iso_url" {
  description = "A URL to the ISO containing the installation image or virtual hard drive (VHD or VHDX) file to clone"
  type        = string
  default     = null
}
variable "iso_urls" {
  description = "Multiple URLs for the ISO to download. Packer will try these in order. If anything goes wrong attempting to download or while downloading a single URL, it will move on to the next. All URLs must point to the same file (same checksum). By default this is empty and iso_url is used. Only one of iso_url or iso_urls can be specified."
  type        = list(string)
  default     = []
}
variable "iso_checksum" {
  description = "The checksum for the ISO file or virtual hard drive file. The type of the checksum is specified within the checksum field as a prefix. The type of the checksum can also be omitted and Packer will try to infer it based on string length."
  type        = string
  default     = null
}
variable "iso_unmount" {
  description = "Remove the mounted ISO from the template after finishing."
  type        = bool
  default     = true
}
variable "iso_keep_cdrom_device" {
  description = "Keep an empty CD-ROM drive in the template when iso_unmount is true."
  type        = bool
  default     = null
}


#################################################
### Additional Iso variables
#################################################
variable "additional_iso_files" {
  description = "Other ISO files attached to the VM. As for the boot ISO, iso_download chooses between iso_file and iso_url."
  type = list(object({
    type                 = optional(string)
    index                = optional(number)
    iso_file             = optional(string)
    iso_url              = optional(string)
    iso_urls             = optional(list(string))
    iso_target_path      = optional(string)
    iso_target_extension = optional(string)
    iso_checksum         = optional(string)
  }))
  default = []
}
variable "additional_cd_files" {
  description = "CDs made of local files (files) or of texts (content = { path = text }), attached to the VM."
  type = list(object({
    type    = optional(string)
    index   = optional(number)
    files   = optional(list(string))
    content = optional(map(string))
    label   = optional(string)
  }))
  default = []
}


#################################################
### boot variables
#################################################
variable "boot_order" {
  description = "Override default boot order. Format example order=virtio0;ide2;net0. Prior to Proxmox 6.2-15 the format was cdn (c:CDROM -> d:Disk -> n:Network)"
  type        = string
  default     = "order=virtio0;scsi0;net0"
}
variable "boot_wait" {
  description = "The time to wait before typing boot_command."
  type        = string
  default     = "10s"
}
variable "boot_key_interval" {
  description = "Boot Key Interval."
  type        = string
  default     = "5ms"
}
variable "boot_keygroup_interval" {
  description = "Time to wait after sending a group of keys."
  type        = string
  default     = null
}
variable "boot_command" {
  description = "boot command instructions"
  type        = list(string)
}


#################################################
### Http packer variables
#################################################
variable "http_interface" {
  description = "Name of the network interface that Packer gets HTTPIP from. Defaults to the first non loopback interface."
  type        = string
  default     = null
}
variable "http_bind_address" {
  description = "This is the bind address for the HTTP server. Defaults to 0.0.0.0 so that it will work with any network interface."
  type        = string
  default     = null
}
variable "http_network_protocol" {
  description = "Network protocol of the HTTP server: tcp, tcp4, tcp6, unix or unixpacket. Plugin default: tcp."
  type        = string
  default     = null
}
variable "http_port_min" {
  description = "First port tried by the HTTP server of Packer."
  type        = number
  default     = 8000
}
variable "http_port_max" {
  description = "Last port tried by the HTTP server of Packer."
  type        = number
  default     = 9000
}
variable "http_directory" {
  description = "Path to a directory to serve using an HTTP server."
  type        = string
  default     = null
}
variable "unattended_content" {
  description = "Answer files put on a CD: { \"name\" = { template = \"file\", vars = { ... } } }. vars replaces the default values."
  type = map(object({
    template = string
    vars     = optional(map(string))
  }))
  default = {}
}
variable "unattended_label" {
  description = "Label of the CD of unattended_content. Ubuntu needs cidata."
  type        = string
  default     = "Unattended CD"
}
variable "http_content" {
  description = "Answer files served over HTTP: { \"/path\" = { template = \"file\", vars = { ... } } }. vars replaces the default values."
  type = map(object({
    template = string
    vars     = optional(map(string))
  }))
  default = {}
}


#################################################
### VM variables
#################################################
variable "vm_id" {
  description = "The ID used to reference the virtual machine. This will also be the ID of the final template. Proxmox VMIDs are unique cluster-wide and are limited to the range 100-999999999. If not given, the next free ID on the cluster will be used."
  type        = number
  default     = 0
}
variable "vm_name" {
  description = "Name of the virtual machine during creation. If not given, a random uuid will be used."
  type        = string
}
variable "vm_memory" {
  description = "How much memory (in megabytes) to give the virtual machine. If ballooning_minimum is also set, memory defines the maximum amount of memory the VM will be able to use."
  type        = number
  default     = 2048
}
variable "vm_ballooning_minimum" {
  description = "Setting this option enables KVM memory ballooning and defines the minimum amount of memory (in megabytes) the VM will have."
  type        = number
  default     = 0
}
variable "vm_cpu_type" {
  description = "CPU type to emulate. host gives the best performance."
  type        = string
  default     = "host"
}
variable "vm_cpu_cores" {
  description = "How many CPU cores to give the virtual machine."
  type        = number
  default     = 2
}
variable "vm_cpu_sockets" {
  description = "How many CPU sockets to give the virtual machine."
  type        = number
  default     = 1
}
variable "vm_numa" {
  description = "support for non-uniform memory access (NUMA) is enabled."
  type        = bool
  default     = false
}
variable "vm_os" {
  description = "The operating system. Can be wxp, w2k, w2k3, w2k8, wvista, win7, win8, win10, l24 (Linux 2.4), l26 (Linux 2.6+), solaris or other."
  type        = string
  default     = "l26"
}
variable "vm_bios" {
  description = "Firmware of the VM: seabios or ovmf (EFI)."
  type        = string
  default     = "seabios"
  validation {
    condition     = contains(["seabios", "ovmf"], var.vm_bios)
    error_message = "The value of vm_bios must be seabios or ovmf."
  }
}
variable "vm_machine_type" {
  description = "Machine type: pc or q35."
  type        = string
  default     = ""
}
variable "start_at_boot" {
  description = "Whether to have the VM startup after the PVE node starts."
  type        = bool
  default     = true
}
variable "qemu_agent" {
  description = "Whether to enable the QEMU Guest Agent. qemu-guest-agent daemon must run the in the quest."
  type        = bool
  default     = true
}
variable "vm_scsi_controller" {
  description = "The SCSI controller model to emulate."
  type        = string
  default     = "virtio-scsi-pci"
}
variable "description" {
  description = "The description of the VM. Shows as the 'Notes' field in the Proxmox GUI."
  type        = string
  default     = ""
}
variable "template_name" {
  description = "Name of the template. Default: vm_name."
  type        = string
  default     = null
}
variable "tags" {
  description = "Tags of the VM."
  type        = list(string)
  default     = []
}
variable "skip_convert_to_template" {
  description = "Keep a VM at the end of the build, instead of a template."
  type        = bool
  default     = null
}
variable "disable_kvm" {
  description = "Disable the KVM hardware virtualization."
  type        = bool
  default     = null
}
variable "vm_interface" {
  description = "Network interface of the VM where Packer reads its IP address. Plugin default: the first one which is not a loopback."
  type        = string
  default     = null
}
variable "qemu_additional_args" {
  description = "Arguments added to the KVM command line, for experts only."
  type        = string
  default     = null
}


#################################################
### VGA variables
#################################################
variable "vga_type" {
  description = "The type of display to virtualize."
  type        = string
  default     = "std"
}

variable "vga_memory" {
  description = "Sets the VGA memory (in MiB)."
  type        = number
  default     = 32
}


#################################################
### DISK
#################################################
variable "disk_storage_pool" {
  description = "Storage pool of the disk."
  type        = string
}
variable "disk_size" {
  description = "Size of the disk with its unit, for example 10G."
  type        = string
}
variable "disk_format" {
  description = "Format of the disk: raw, qcow2, vmdk..."
  type        = string
  default     = "raw"
}
variable "disk_io_thread" {
  description = "Use one I/O thread per disk controller. Requires virtio-scsi-single."
  type        = bool
  default     = false
}
variable "disk_type" {
  description = "Bus of the disk: scsi, sata, virtio or ide."
  type        = string
  default     = "scsi"
}
variable "disk_cache" {
  description = "Cache of the disk: none, writethrough, writeback, unsafe or directsync."
  type        = string
  default     = "none"
}
variable "disk_asyncio" {
  description = "Asynchronous I/O: native, threads or io_uring. Plugin default: io_uring."
  type        = string
  default     = null
}
variable "disk_exclude_from_backup" {
  description = "Exclude the disk from the Proxmox backups."
  type        = bool
  default     = null
}
variable "disk_discard" {
  description = "Send the TRIM commands to the storage."
  type        = bool
  default     = null
}
variable "disk_ssd" {
  description = "Present the disk as an SSD, not possible with virtio."
  type        = bool
  default     = null
}
variable "additional_disks" {
  description = "Disks added after the first one. By default, same storage pool, type and format as the first one."
  type = list(object({
    disk_size           = string
    storage_pool        = optional(string)
    type                = optional(string)
    format              = optional(string)
    cache_mode          = optional(string)
    io_thread           = optional(bool)
    asyncio             = optional(string)
    exclude_from_backup = optional(bool)
    discard             = optional(bool)
    ssd                 = optional(bool)
  }))
  default = []
}
variable "efi_config" {
  description = "EFI disk, at most one. Needed when vm_bios is ovmf."
  type = list(object({
    efi_storage_pool  = string
    efi_format        = optional(string)
    pre_enrolled_keys = optional(bool)
    efi_type          = optional(string)
  }))
  default = []
}
variable "tpm_config" {
  description = "Virtual TPM, its version is v1.2 or v2.0. Plugin default: v2.0."
  type = object({
    tpm_storage_pool = string
    tpm_version      = optional(string)
  })
  default = null
}
variable "rng0" {
  description = "Random number generator given to the VM, for example { source = \"/dev/urandom\", max_bytes = 1024, period = 1000 }."
  type = object({
    source    = string
    max_bytes = number
    period    = optional(number)
  })
  default = null
}
variable "pci_devices" {
  description = "PCI devices of the host given to the VM: host or mapping is mandatory."
  type = list(object({
    host          = optional(string)
    mapping       = optional(string)
    pcie          = optional(bool)
    mdev          = optional(string)
    legacy_igd    = optional(bool)
    hide_rombar   = optional(bool)
    romfile       = optional(string)
    x_vga         = optional(bool)
    vendor_id     = optional(string)
    device_id     = optional(string)
    sub_vendor_id = optional(string)
    sub_device_id = optional(string)
  }))
  default = []
}
variable "serials" {
  description = "Serial ports, at most 4: socket or a device of the host such as /dev/ttyS0."
  type        = list(string)
  default     = ["socket"]
}

#################################################
### Network Adapter
#################################################
variable "network_adapters_bridge" {
  description = "Bridge to which the network device should be attached."
  type        = string
  default     = "vmbr0"
}
variable "network_adapters_model" {
  description = "Network Card Model."
  type        = string
  default     = "virtio"
}
variable "network_adapters_firewall" {
  description = "Whether to enable the Proxmox firewall on this network device."
  type        = bool
  default     = false
}
variable "network_adapters_vlan_tag" {
  description = "The VLAN tag to apply to packets on this device."
  type        = number
  default     = null
}
variable "network_adapter_mac" {
  description = "Override the randomly generated MAC Address for the VM."
  type        = string
  default     = null
}
variable "network_adapters_packet_queues" {
  description = "Number of packet queues of the network card, only with virtio."
  type        = number
  default     = null
}
variable "network_adapters_mtu" {
  description = "MTU of the network card, 1 to use the one of the bridge."
  type        = number
  default     = null
}
variable "additional_network_adapters" {
  description = "Network cards added after the first one. The default model is network_adapters_model."
  type = list(object({
    bridge        = string
    model         = optional(string)
    mac_address   = optional(string)
    firewall      = optional(bool)
    vlan_tag      = optional(number)
    packet_queues = optional(number)
    mtu           = optional(number)
  }))
  default = []
}


#################################################
### Misc variables
#################################################
variable "task_timeout" {
  description = "The timeout for Promox API operations, e.g. clones."
  type        = string
  default     = "5m"
}
variable "cloud_init" {
  description = "Wether to add a Cloud-Init CDROM drive after the virtual machine has been converted to a template."
  type        = bool
  default     = false
}

variable "cloud_init_storage_pool" {
  description = "Name of the Proxmox storage pool to store the Cloud-Init CDROM on."
  type        = string
  default     = null
}
variable "cloud_init_disk_type" {
  description = "Bus of the Cloud-Init drive: scsi, sata or ide. Plugin default: ide."
  type        = string
  default     = null
}
variable "cloud_init_disable_upgrade_packages" {
  description = "Disable the upgrade of the packages by Cloud-Init."
  type        = bool
  default     = null
}


#################################################
### Communicator variables
#################################################
variable "communicator" {
  description = "The packer communicator to use"
  type        = string
  default     = "ssh"
  validation {
    condition     = contains(["ssh", "winrm"], var.communicator)
    error_message = "The value of communicator must be ssh or winrm."
  }
}
variable "pause_before_connecting" {
  description = "We recommend that you enable SSH or WinRM as the very last step in your guest's bootstrap script, but sometimes you may have a race condition where you need Packer to wait before attempting to connect to your guest."
  type        = string
  default     = null
}
variable "ssh_host" {
  description = "The address to SSH to. This usually is automatically configured by the builder."
  type        = string
  default     = ""
}
variable "ssh_port" {
  description = "The port to connect to SSH."
  type        = number
  default     = 22
}
variable "ssh_username" {
  description = "The username to connect to SSH with. Required if using SSH."
  type        = string
  default     = "packer"
}
variable "ssh_password" {
  description = "A plaintext password to use to authenticate with SSH."
  type        = string
  sensitive   = true
  default     = ""
}
variable "ssh_ciphers" {
  description = "This overrides the value of ciphers supported by default by Golang."
  type        = list(string)
  default     = ["aes128-gcm@openssh.com", "chacha20-poly1305@openssh.com", "aes128-ctr", "aes192-ctr", "aes256-ctr", ]
}
variable "ssh_clear_authorized_keys" {
  description = "Remove the temporary key of Packer from the authorized_keys files."
  type        = bool
  default     = false
}
variable "ssh_key_exchange_algorithms" {
  description = "If set, Packer will override the value of key exchange (kex) algorithms supported by default by Golang."
  type        = list(string)
  default     = []
}
variable "ssh_certificate_file" {
  description = "Path to user certificate used to authenticate with bastion host. The ~ can be used in path and will be expanded to the home directory of current user"
  type        = string
  default     = ""
}
variable "ssh_pty" {
  description = "If true, a PTY will be requested for the SSH connection."
  type        = bool
  default     = false
}
variable "ssh_timeout" {
  description = "The time to wait for SSH to become available. Packer uses this to determine when the machine has booted so this is usually quite long. "
  type        = string
  default     = "15m"
}
variable "ssh_disable_agent_forwarding" {
  description = " If true, SSH agent forwarding will be disabled"
  type        = bool
  default     = false
}
variable "ssh_handshake_attempts" {
  description = "The number of handshakes to attempt with SSH once it can connect. "
  type        = number
  default     = 10
}
variable "ssh_bastion_host" {
  description = " A bastion host to use for the actual SSH connection."
  type        = string
  default     = ""
}
variable "ssh_bastion_port" {
  description = "The port of the bastion host."
  type        = number
  default     = 22
}
variable "ssh_bastion_agent_auth" {
  description = "Use the local SSH agent to connect to the bastion."
  type        = bool
  default     = false
}
variable "ssh_bastion_username" {
  description = "Username of the bastion."
  type        = string
  default     = ""
}
variable "ssh_bastion_password" {
  description = "Password of the bastion."
  type        = string
  sensitive   = true
  default     = ""
}
variable "ssh_bastion_interactive" {
  description = "Use the keyboard-interactive authentication on the bastion."
  type        = bool
  default     = false
}
variable "ssh_private_key_file" {
  description = "Path to a private key file used to connect with SSH."
  type        = string
  default     = null
}
variable "ssh_agent_auth" {
  description = "Use the local SSH agent to connect."
  type        = bool
  default     = null
}
variable "ssh_keypair_name" {
  description = "Name of the key pair already known by the VM. Requires ssh_private_key_file or ssh_agent_auth."
  type        = string
  default     = null
}
variable "temporary_key_pair_type" {
  description = "Type of the temporary key: ecdsa, ed25519 or rsa. Plugin default: rsa."
  type        = string
  default     = null
}
variable "temporary_key_pair_bits" {
  description = "Number of bits of the temporary key."
  type        = number
  default     = null
}
variable "ssh_file_transfer_method" {
  description = "How to transfer the files: scp or sftp. Plugin default: scp."
  type        = string
  default     = null
}
variable "ssh_keep_alive_interval" {
  description = "Time between two keep alive messages, -1s to disable them. Plugin default: 5s."
  type        = string
  default     = null
}
variable "ssh_read_write_timeout" {
  description = "Maximum time to wait for the end of a remote command. Disabled by default."
  type        = string
  default     = null
}
variable "ssh_remote_tunnels" {
  description = "Ports of the VM forwarded to this machine: [\"REMOTE_PORT:LOCAL_HOST:LOCAL_PORT\"]."
  type        = list(string)
  default     = null
}
variable "ssh_local_tunnels" {
  description = "Ports of this machine forwarded to the VM: [\"LOCAL_PORT:REMOTE_HOST:REMOTE_PORT\"]."
  type        = list(string)
  default     = null
}
variable "ssh_bastion_private_key_file" {
  description = "Path to a private key file used to connect to the bastion."
  type        = string
  default     = null
}
variable "ssh_bastion_certificate_file" {
  description = "Path to a user certificate used to connect to the bastion."
  type        = string
  default     = null
}
variable "ssh_proxy_host" {
  description = "SOCKS proxy used for the SSH connection."
  type        = string
  default     = null
}
variable "ssh_proxy_port" {
  description = "Port of the SOCKS proxy. Plugin default: 1080."
  type        = number
  default     = null
}
variable "ssh_proxy_username" {
  description = "Username of the SOCKS proxy."
  type        = string
  default     = null
}
variable "ssh_proxy_password" {
  description = "Password of the SOCKS proxy."
  type        = string
  sensitive   = true
  default     = null
}


#################################################
### Winrm variables
#################################################
variable "winrm_username" {
  type        = string
  description = "The username to use to connect to WinRM."
  default     = null
}

variable "winrm_password" {
  type        = string
  description = "The password to use to connect to WinRM."
  sensitive   = true
  default     = null
}
variable "winrm_host" {
  type        = string
  description = "The address for WinRM to connect to."
  default     = null
}

variable "winrm_no_proxy" {
  type        = bool
  description = "Setting this to true adds the remote host:port to the NO_PROXY environment variable. This has the effect of bypassing any configured proxies when connecting to the remote host."
  default     = false
}

variable "winrm_port" {
  type        = number
  description = "The WinRM port to connect to. This defaults to 5985 for plain unencrypted connection and 5986 for SSL when winrm_use_ssl is set to true."
  default     = 5985
}

variable "winrm_timeout" {
  type        = string
  description = "The amount of time to wait for WinRM to become available. This defaults to 30m since setting up a Windows machine generally takes a long time."
  default     = "15m"
}

variable "winrm_use_ssl" {
  type        = bool
  description = "If true, use HTTPS for WinRM."
  default     = false
}

variable "winrm_insecure" {
  type        = bool
  description = "If true, do not check server certificate chain and host name."
  default     = false
}

variable "winrm_use_ntlm" {
  type        = bool
  description = "If true, NTLMv2 authentication (with session security) will be used for WinRM, rather than default (basic authentication), removing the requirement for basic authentication to be enabled within the target guest. Further reading for remote connection authentication can be found here."
  default     = false
}


#################################################
### Custom templates http or cd variables
#################################################
variable "internet_install" {
  description = "Install the packages from the Internet, and not from the ISO."
  type        = bool
  default     = true
}
variable "filesystem_type" {
  description = "Type of the /boot filesystem: ext4 or xfs."
  type        = string
  default     = "ext4"
}
variable "root_password" {
  description = "Password of root in the answer file, or its key in Vault."
  type        = string
  sensitive   = true
}
variable "net_ip" {
  description = "IP address of the VM during the installation."
  type        = string
  default     = ""
}
variable "net_gateway" {
  description = "Gateway of the VM during the installation."
  type        = string
  default     = ""
}
variable "net_netmask" {
  description = "Netmask of the VM during the installation."
  type        = string
  default     = "255.255.255.0"
}

variable "net_dns" {
  description = "DNS server of the VM during the installation."
  type        = string
  default     = "8.8.8.8"
}

variable "timezone" {
  description = "Timezone of the system."
  type        = string
  default     = "Europe/Paris"
}

variable "locales" {
  description = "Locale of the system."
  type        = string
  default     = "en_US.UTF-8"
}

variable "keyboard_layout" {
  description = "Keyboard layout of the system."
  type        = string
  default     = "us"
}

variable "disk_name" {
  description = "Name of the disk where the system is installed, for example sda or nvme0n1."
  type        = string
  default     = "sda"
}

variable "disk_boot_size" {
  description = "Size of /boot in MB."
  type        = number
  default     = 640
}

variable "disk_swap_size" {
  description = "Size of the swap in MB."
  type        = number
  default     = 1024
}

variable "http_proxy" {
  description = "Proxy used by the installation. Empty to not use any."
  type        = string
  default     = ""
}
variable "major_version" {
  description = "Major version of the system, used by the answer files."
  type        = string
  default     = ""
}
variable "kernel_uek" {
  description = "Install the Oracle kernel (UEK) instead of the Red Hat one. Only used by the answer file of Oracle Linux."
  type        = bool
  default     = false
}

#################################################
### Local Secrets variables
#################################################
variable "secrets_method" {
  description = "Where the credentials come from: plain (the variables) or vault (the variables contain the keys)."
  type        = string
  default     = "plain"
  validation {
    condition     = contains(["plain", "vault"], var.secrets_method)
    error_message = "The value of secrets_method must be plain or vault."
  }
}

variable "vault_kv_path" {
  description = "Path of the credentials in Vault, for example kv/data/packer. They are in its proxmox and ssh subfolders."
  type        = string
  default     = ""
}


#################################################
### Provisioner variables
#################################################
variable "ansible_path" {
  description = "Directory with ansible.cfg, inventory, playbooks and roles/base."
  type        = string
}
variable "ansible_playbook" {
  description = "Name of the playbook, in the playbooks directory of ansible_path."
  type        = string
  default     = "packer.yml"
}

variable "ansible_groups" {
  description = "Groups of the VM in the inventory."
  type        = list(string)
  default     = []
}
variable "ansible_extra_arguments" {
  description = "Arguments added to the ansible-playbook command."
  type        = list(string)
  default     = []
}
variable "ansible_extra_env_vars" {
  description = "Environment variables added for Ansible: [\"NAME=value\"]."
  type        = list(string)
  default     = []
}
variable "ansible_command" {
  description = "Path of the ansible-playbook command."
  type        = string
  default     = null
}
variable "ansible_ssh_extra_args" {
  description = "Value of --ssh-extra-args. Plugin default: -o IdentitiesOnly=yes."
  type        = list(string)
  default     = null
}
variable "ansible_empty_groups" {
  description = "Groups added to the inventory without any host."
  type        = list(string)
  default     = null
}
variable "ansible_inventory_file" {
  description = "Inventory file to use instead of the generated one."
  type        = string
  default     = null
}
variable "ansible_inventory_file_template" {
  description = "Template of the lines added to the generated inventory."
  type        = string
  default     = null
}
variable "ansible_keep_inventory_file" {
  description = "Keep the generated inventory after the build."
  type        = bool
  default     = null
}
variable "ansible_galaxy_file" {
  description = "Requirements file of the roles and collections to install before the playbook."
  type        = string
  default     = null
}
variable "ansible_galaxy_command" {
  description = "Path of the ansible-galaxy command."
  type        = string
  default     = null
}
variable "ansible_galaxy_force_install" {
  description = "Install the roles again even if they exist."
  type        = bool
  default     = null
}
variable "ansible_galaxy_force_with_deps" {
  description = "Install the roles and their dependencies again even if they exist."
  type        = bool
  default     = null
}
variable "ansible_collections_path" {
  description = "Directory where the collections of galaxy_file are installed."
  type        = string
  default     = null
}
variable "ansible_skip_version_check" {
  description = "Do not check that Ansible is installed."
  type        = bool
  default     = null
}
variable "ansible_winrm_use_http" {
  description = "Force Ansible to use HTTP for WinRM."
  type        = bool
  default     = null
}
variable "ansible_use_proxy" {
  description = "Connect Ansible through a local proxy opened by Packer. The six next variables need it."
  type        = bool
  default     = false
}
variable "ansible_local_port" {
  description = "First port tried by the local proxy."
  type        = number
  default     = null
}
variable "ansible_proxy_key_type" {
  description = "Type of the key of the local proxy: ECDSA or RSA. Plugin default: ECDSA."
  type        = string
  default     = null
}
variable "ansible_ssh_host_key_file" {
  description = "Host key of the local proxy, generated by default."
  type        = string
  default     = null
}
variable "ansible_ssh_authorized_key_file" {
  description = "Public key accepted by the local proxy, generated by default."
  type        = string
  default     = null
}
variable "ansible_use_sftp" {
  description = "Use SFTP through the local proxy."
  type        = bool
  default     = null
}
variable "ansible_sftp_command" {
  description = "SFTP command run on the VM. Plugin default: /usr/lib/sftp-server -e."
  type        = string
  default     = null
}
