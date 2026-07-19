output "id" {
  description = <<-EOT
    Distinguished Name (DN) of the 802.1x port authentication interface policy —
    uni/infra/portauthpol-{name}. This is the primary cross-module reference:
    interface/port policy groups (leaf access port policy group, leaf access
    bundle policy group, etc.) reference this policy by name when they wire a
    relation to it.
  EOT
  value       = aci_dot1x_port_authentication_interface_policy.this.id
}

output "name" {
  description = "The 802.1x port authentication interface policy name (l2PortAuthPol.name)."
  value       = aci_dot1x_port_authentication_interface_policy.this.name
}
