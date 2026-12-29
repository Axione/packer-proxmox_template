# The values come from Vault, or from the variables when secrets_method is "plain".
# With Vault, the variables contain the names of the keys. The variables left to null are not read.
# The loop on an empty list avoids any call to Vault with "plain": a condition would call it anyway.
# Only the passwords are sensitive: Packer hides these values everywhere in its output, a username would hide too many words.
locals {
  vault_calls = var.secrets_method == "vault" ? [1] : []
}

local "proxmox_host" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/proxmox", var.proxmox_host)], [var.proxmox_host])[0]
}

local "proxmox_username" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/proxmox", var.proxmox_username)], [var.proxmox_username])[0]
}

local "proxmox_password" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/proxmox", var.proxmox_password) if var.proxmox_password != null], [var.proxmox_password])[0]
  sensitive  = true
}

local "proxmox_token" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/proxmox", var.proxmox_token) if var.proxmox_token != null], [var.proxmox_token])[0]
  sensitive  = true
}

local "root_password" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/ssh", var.root_password)], [var.root_password])[0]
  sensitive  = true
}

local "ssh_username" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/ssh", var.ssh_username)], [var.ssh_username])[0]
}

local "ssh_password" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/ssh", var.ssh_password)], [var.ssh_password])[0]
  sensitive  = true
}

local "winrm_username" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/ssh", var.winrm_username) if var.winrm_username != null], [var.winrm_username])[0]
}

local "winrm_password" {
  expression = concat([for call in local.vault_calls : vault("${var.vault_kv_path}/ssh", var.winrm_password) if var.winrm_password != null], [var.winrm_password])[0]
  sensitive  = true
}
