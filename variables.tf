variable "dot1x_interface_policy" {
  description = <<-EOT
    The ACI 802.1x port authentication interface policy to manage (resource
    aci_dot1x_port_authentication_interface_policy, class l2PortAuthPol, DN
    uni/infra/portauthpol-{name}).

    An 802.1x port authentication interface policy is a fabric access
    (infrastructure) policy that controls IEEE 802.1x port-based network
    access control on the fabric ports it is assigned to — the authentication
    mode, host mode, and the supplicant/server timers and re-authentication
    behavior that govern the exchange with an authentication server. It has
    no ACI parent of its own — it is created directly under the fabric-wide
    `uni/infra` container and is referenced by name from interface/port
    policy groups, never nested under a tenant. The minimal call (only
    `name`) produces the safe object: the policy stays administratively
    disabled (no behavior change until explicitly enabled), host mode stays
    at the single-endpoint default, the nested `configuration` stays at the
    provider's own timer/mode defaults, and the Terraform orchestrator
    annotation is preserved so the object is identifiable in APIC.

    object({
      name        = string                                     # REQUIRED. Policy name; immutable — a change forces replacement. 1-64 chars.
      admin_state = optional(string, "disabled")                # Administrative state of the policy. One of: disabled, enabled.
      host_mode   = optional(string, "single-host")             # Endpoints-per-port model. One of: single-host, multi-host, multi-domain, multi-auth.

      configuration = optional(object({                                    # Nested 802.1x timer/mode configuration (l2PortAuthPol child).
        authentication_mode                = optional(string, "eap")       # One of: eap, bypass.
        maximum_reauthentication_requests  = optional(string, "2")         # Range 1-10.
        maximum_requests                   = optional(string, "2")        # Range 2-10.
        reauthenticate                     = optional(bool, false)         # Enable periodic re-authentication. Rendered as "yes"/"no".
        reauthentication_period            = optional(string, "3600")      # Seconds. Range 1-2147483.
        server_timeout                     = optional(string, "30")        # Seconds. Range 1-65535.
        supplicant_timeout                 = optional(string, "30")        # Seconds. Range 1-65535.
        transmit_period                    = optional(string, "30")        # Seconds. Range 1-65535.
        annotation                         = optional(string, "orchestrator:terraform") # Distinct annotation on the nested configuration object.
        annotations                        = optional(map(string), {})     # ACI tagAnnotation {key,value} pairs on the configuration object.
        tags                                = optional(map(string), {})    # ACI tagTag {key,value} pairs on the configuration object.
      }), {})

      annotation  = optional(string, "orchestrator:terraform") # ACI annotation marker; preserved so Terraform-managed objects are identifiable in APIC.
      name_alias  = optional(string, null)                     # Display alias shown in the APIC GUI.
      description = optional(string, null)                     # Free-form description.
      owner_key   = optional(string, null)                     # Client key for entity correlation.
      owner_tag   = optional(string, null)                     # Client tag (e.g. who/what created the object).
      annotations = optional(map(string), {})                  # ACI tagAnnotation {key,value} pairs, given as a {key = value} map. Empty manages none.
      tags        = optional(map(string), {})                  # ACI tagTag {key,value} pairs, given as a {key = value} map. Empty manages none.
    })
  EOT

  type = object({
    name        = string
    admin_state = optional(string, "disabled")
    host_mode   = optional(string, "single-host")

    configuration = optional(object({
      authentication_mode               = optional(string, "eap")
      maximum_reauthentication_requests = optional(string, "2")
      maximum_requests                  = optional(string, "2")
      reauthenticate                    = optional(bool, false)
      reauthentication_period           = optional(string, "3600")
      server_timeout                    = optional(string, "30")
      supplicant_timeout                = optional(string, "30")
      transmit_period                   = optional(string, "30")
      annotation                        = optional(string, "orchestrator:terraform")
      annotations                       = optional(map(string), {})
      tags                              = optional(map(string), {})
    }), {})

    annotation  = optional(string, "orchestrator:terraform")
    name_alias  = optional(string, null)
    description = optional(string, null)
    owner_key   = optional(string, null)
    owner_tag   = optional(string, null)
    annotations = optional(map(string), {})
    tags        = optional(map(string), {})
  })

  validation {
    condition     = length(var.dot1x_interface_policy.name) >= 1 && length(var.dot1x_interface_policy.name) <= 64
    error_message = "dot1x_interface_policy.name must be 1-64 characters (the ACI managed-object name limit)."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]+$", var.dot1x_interface_policy.name))
    error_message = "dot1x_interface_policy.name may contain only letters, digits, and the characters _ . : - (ACI naming rules; no spaces)."
  }

  validation {
    condition     = contains(["disabled", "enabled"], var.dot1x_interface_policy.admin_state)
    error_message = "dot1x_interface_policy.admin_state must be one of: disabled, enabled (verified against the live provider schema)."
  }

  validation {
    condition     = contains(["single-host", "multi-host", "multi-domain", "multi-auth"], var.dot1x_interface_policy.host_mode)
    error_message = "dot1x_interface_policy.host_mode must be one of: single-host, multi-host, multi-domain, multi-auth (verified against the live provider schema)."
  }

  validation {
    condition     = contains(["eap", "bypass"], var.dot1x_interface_policy.configuration.authentication_mode)
    error_message = "dot1x_interface_policy.configuration.authentication_mode must be one of: eap, bypass (verified against the live provider schema)."
  }

  validation {
    condition = (
      can(regex("^[0-9]+$", var.dot1x_interface_policy.configuration.maximum_reauthentication_requests)) &&
      tonumber(var.dot1x_interface_policy.configuration.maximum_reauthentication_requests) >= 1 &&
      tonumber(var.dot1x_interface_policy.configuration.maximum_reauthentication_requests) <= 10
    )
    error_message = "dot1x_interface_policy.configuration.maximum_reauthentication_requests must be a whole number in the range 1-10."
  }

  validation {
    condition = (
      can(regex("^[0-9]+$", var.dot1x_interface_policy.configuration.maximum_requests)) &&
      tonumber(var.dot1x_interface_policy.configuration.maximum_requests) >= 2 &&
      tonumber(var.dot1x_interface_policy.configuration.maximum_requests) <= 10
    )
    error_message = "dot1x_interface_policy.configuration.maximum_requests must be a whole number in the range 2-10."
  }

  validation {
    condition = (
      can(regex("^[0-9]+$", var.dot1x_interface_policy.configuration.reauthentication_period)) &&
      tonumber(var.dot1x_interface_policy.configuration.reauthentication_period) >= 1 &&
      tonumber(var.dot1x_interface_policy.configuration.reauthentication_period) <= 2147483
    )
    error_message = "dot1x_interface_policy.configuration.reauthentication_period must be a whole number of seconds in the range 1-2147483."
  }

  validation {
    condition = (
      can(regex("^[0-9]+$", var.dot1x_interface_policy.configuration.server_timeout)) &&
      tonumber(var.dot1x_interface_policy.configuration.server_timeout) >= 1 &&
      tonumber(var.dot1x_interface_policy.configuration.server_timeout) <= 65535
    )
    error_message = "dot1x_interface_policy.configuration.server_timeout must be a whole number of seconds in the range 1-65535."
  }

  validation {
    condition = (
      can(regex("^[0-9]+$", var.dot1x_interface_policy.configuration.supplicant_timeout)) &&
      tonumber(var.dot1x_interface_policy.configuration.supplicant_timeout) >= 1 &&
      tonumber(var.dot1x_interface_policy.configuration.supplicant_timeout) <= 65535
    )
    error_message = "dot1x_interface_policy.configuration.supplicant_timeout must be a whole number of seconds in the range 1-65535."
  }

  validation {
    condition = (
      can(regex("^[0-9]+$", var.dot1x_interface_policy.configuration.transmit_period)) &&
      tonumber(var.dot1x_interface_policy.configuration.transmit_period) >= 1 &&
      tonumber(var.dot1x_interface_policy.configuration.transmit_period) <= 65535
    )
    error_message = "dot1x_interface_policy.configuration.transmit_period must be a whole number of seconds in the range 1-65535."
  }
}
