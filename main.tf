# ── Keystone: the 802.1x port authentication interface policy ───────────────
# The 802.1x port authentication interface policy (l2PortAuthPol) is a fabric
# access (infrastructure) policy; its id is the Distinguished Name (DN)
# uni/infra/portauthpol-{name}. It takes no ACI parent variable — it is
# created directly under the fabric-wide uni/infra container and is consumed
# by name from interface/port policy groups elsewhere in the access-policy
# model. `name` is immutable — a change forces a new policy.
resource "aci_dot1x_port_authentication_interface_policy" "this" {
  name = var.dot1x_interface_policy.name

  admin_state = var.dot1x_interface_policy.admin_state
  host_mode   = var.dot1x_interface_policy.host_mode

  annotation  = var.dot1x_interface_policy.annotation
  name_alias  = var.dot1x_interface_policy.name_alias
  description = var.dot1x_interface_policy.description
  owner_key   = var.dot1x_interface_policy.owner_key
  owner_tag   = var.dot1x_interface_policy.owner_tag

  # ACI metadata lists (tagAnnotation / tagTag). Accepted as {key = value} maps
  # for ergonomics and converted to the provider's {key, value} object shape.
  # Left unmanaged (null) when empty so the module never fights
  # provider-computed state.
  annotations = length(var.dot1x_interface_policy.annotations) > 0 ? [
    for k, v in var.dot1x_interface_policy.annotations : { key = k, value = v }
  ] : null
  tags = length(var.dot1x_interface_policy.tags) > 0 ? [
    for k, v in var.dot1x_interface_policy.tags : { key = k, value = v }
  ] : null

  # Nested 802.1x timer/mode configuration (l2PortAuthPol child, nesting=single).
  # This object carries its own annotation / annotations / tags, distinct from
  # the keystone's own metadata tail above. reauthenticate is surfaced to
  # callers as a bool and rendered here as the provider's "yes"/"no" string.
  configuration = {
    authentication_mode               = var.dot1x_interface_policy.configuration.authentication_mode
    maximum_reauthentication_requests = var.dot1x_interface_policy.configuration.maximum_reauthentication_requests
    maximum_requests                  = var.dot1x_interface_policy.configuration.maximum_requests
    reauthenticate                    = var.dot1x_interface_policy.configuration.reauthenticate ? "yes" : "no"
    reauthentication_period           = var.dot1x_interface_policy.configuration.reauthentication_period
    server_timeout                    = var.dot1x_interface_policy.configuration.server_timeout
    supplicant_timeout                = var.dot1x_interface_policy.configuration.supplicant_timeout
    transmit_period                   = var.dot1x_interface_policy.configuration.transmit_period
    annotation                        = var.dot1x_interface_policy.configuration.annotation

    annotations = length(var.dot1x_interface_policy.configuration.annotations) > 0 ? [
      for k, v in var.dot1x_interface_policy.configuration.annotations : { key = k, value = v }
    ] : null
    tags = length(var.dot1x_interface_policy.configuration.tags) > 0 ? [
      for k, v in var.dot1x_interface_policy.configuration.tags : { key = k, value = v }
    ] : null
  }
}
