# 💙 Cisco ACI **802.1x Port Authentication Interface Policy** Terraform Module

> Manage a Cisco ACI **802.1x port authentication interface policy** — a fabric access policy (class `l2PortAuthPol`, DN `uni/infra/portauthpol-{name}`) that controls IEEE 802.1x port-based network access control on the fabric ports it is assigned to — as a typed, secure-by-default building block targeting `CiscoDevNet/aci ~> 2.20`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.3.0-7B42BC?logo=terraform&logoColor=white)
![Provider](https://img.shields.io/badge/CiscoDevNet%2Faci-~%3E%202.20-00BCEB?logo=cisco&logoColor=white)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resources](https://img.shields.io/badge/resources-1-2E7D32)

## 🧩 Overview

This module manages a single ACI 802.1x port authentication interface policy and its nested timer/mode configuration as one coherent, secure-by-default unit:

- 🔐 **The 802.1x port authentication interface policy** (`aci_dot1x_port_authentication_interface_policy.this`) — a fabric access (infrastructure) policy in the ACI Management Information Tree (MIT), addressed by the Distinguished Name `uni/infra/portauthpol-{name}`.
- 🎛️ **Administrative state and host mode** — `admin_state` (`enabled` / `disabled`) gates whether the policy enforces 802.1x at all; `host_mode` (`single-host` / `multi-host` / `multi-domain` / `multi-auth`) selects the endpoints-per-port authentication model.
- ⏱️ **A nested `configuration` object** — the authentication mode (`eap` / `bypass`), periodic re-authentication behavior, and the supplicant/server timers that govern the 802.1x exchange, each range-validated at plan time even though the provider types them as strings.
- 🏷️ **The ACI metadata tail — twice over** — `annotation` (preserved as `orchestrator:terraform`), `name_alias`, and `description` on the keystone, plus a **separate** `annotation` / `annotations` / `tags` set on the nested `configuration` object.
- 🔑 **No parent DN, no credentials** — the policy is a fabric-infrastructure object created directly under `uni/infra`; authentication and the APIC URL are the caller's provider concern and are never module variables.

> 💡 **Why it matters:** 802.1x interface policies are the building block that lets a fabric enforce identity-based network access control at the port level — getting the authentication mode, host mode, and re-authentication timers right once means every policy group that consumes it inherits a consistent, auditable access-control posture.

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support
in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules
actively maintained and continually improving. Thank you for being part of the community!

## 🗺️ Where this fits in the family

```mermaid
graph LR
  apic["Cisco APIC fabric (provider auth, out of band)"]:::ext
  dot1x["terraform-aci-dot1x-interface-policy (this module)"]:::this
  cls["aci_dot1x_port_authentication_interface_policy - class l2PortAuthPol - DN uni/infra/portauthpol-{name}"]:::keystone
  lapg["terraform-aci-leaf-access-port-policy-group"]:::sib
  labpg["terraform-aci-leaf-access-bundle-policy-group"]:::sib
  cdp["terraform-aci-cdp-interface-policy"]:::sib
  mcp["terraform-aci-mcp-interface-policy"]:::sib
  poe["terraform-aci-poe-interface-policy"]:::sib

  apic -->|"provider configured by caller"| dot1x
  dot1x -->|"manages"| cls
  dot1x -->|"dot1x_interface_policy_name (by name)"| lapg
  dot1x -->|"dot1x_interface_policy_name (by name)"| labpg
  cdp -.->|"sibling access policy"| dot1x
  mcp -.->|"sibling access policy"| dot1x
  poe -.->|"sibling access policy"| dot1x

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef keystone fill:#0D274D,color:#fff,stroke:#0D274D;
  classDef sib fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef ext fill:#eeeeff,color:#333,stroke:#9999ff;
```

The 802.1x port authentication interface policy is a leaf object in the fabric access-policy tree — it takes no parent DN and emits an `id` (its DN, `uni/infra/portauthpol-{name}`) and `name` that leaf/spine interface and port-channel policy groups consume when they wire an 802.1x relation.

## 🧬 What this module builds

```mermaid
graph TD
  n["dot1x_interface_policy.name (required, immutable)"]:::in
  as["admin_state / host_mode"]:::in
  cfg["configuration (authentication_mode, timers, reauthenticate)"]:::in
  meta["annotation / name_alias / description / owner_key / owner_tag"]:::in
  at["annotations / tags (key/value maps, keystone + configuration)"]:::in
  this["aci_dot1x_port_authentication_interface_policy.this (keystone, l2PortAuthPol)"]:::this
  oid["output: id (DN uni/infra/portauthpol-{name})"]:::out
  onm["output: name"]:::out

  n --> this
  as --> this
  cfg --> this
  meta --> this
  at --> this
  this --> oid
  this --> onm

  classDef this fill:#00BCEB,color:#fff,stroke:#00BCEB;
  classDef in fill:#f5f5f5,color:#333,stroke:#cccccc;
  classDef out fill:#eeeeff,color:#333,stroke:#9999ff;
```

**Resource inventory**

| Resource | Name | Cardinality | Role |
|---|---|---|---|
| `aci_dot1x_port_authentication_interface_policy` | `this` | 1 (keystone) | The 802.1x port authentication interface policy (`l2PortAuthPol`), including its nested `configuration` object. |

## ✅ Provider / Versions

| Requirement | Value |
|---|---|
| Terraform | `>= 1.3.0` (uses `optional()` object defaults) |
| Provider | `CiscoDevNet/aci ~> 2.20` |
| Provider block | **None in this module** — the caller configures and authenticates the provider (username/password, X.509 signature, or login domain) out of band. |
| Scope | None — the policy is a fabric-infrastructure object created directly under `uni/infra` (no parent DN). |
| Minimum APIC version | 3.0(1k), per the provider's documented minimum for this resource. |

**Schema notes that bite** (verified against the live provider schema):

- 🔒 **`dot1x_interface_policy.name` is immutable.** Changing it forces replacement — a new policy DN, and any interface/port policy group still referencing the old name by relation is affected on the next apply.
- ℹ️ **`admin_state` and `host_mode` are closed enums**, confirmed against the live provider's validator errors: `admin_state` is `"disabled"` or `"enabled"` (default `"disabled"`); `host_mode` is one of `"single-host"`, `"multi-host"`, `"multi-domain"`, `"multi-auth"` (default `"single-host"`).
- ⚠️ **`configuration` is a nested single-object attribute with its own metadata tail.** It carries a **separate** `annotation` / `annotations` / `tags` distinct from the keystone's own — both levels are managed independently by this module, assigned with `=`, not as an HCL `block {}`.
- ℹ️ **`configuration.authentication_mode` is a closed enum**: `"eap"` or `"bypass"` (default `"eap"`), confirmed the same way.
- ⚠️ **`configuration.reauthenticate` is a `"yes"`/`"no"` string in the provider schema**, not a native bool. This module surfaces it to callers as `bool` and renders the string in `main.tf`.
- ℹ️ **The numeric `configuration` fields are string-typed by the live schema** (`maximum_reauthentication_requests` 1-10, `maximum_requests` 2-10, `reauthentication_period` 1-2147483, `server_timeout`/`supplicant_timeout`/`transmit_period` 1-65535 seconds) — the ACI SDK's convention for numeric attributes. This module keeps the string type but range-validates every one at plan time.
- ℹ️ **`aci_dot1x_port_authentication_interface_policy` is a migrated (plugin-framework) resource** in this provider line. `annotations` and `tags` (at both nesting levels) are typed `{ key, value }` lists — assigned with `=`, not as HCL `block {}` stanzas.
- ⚠️ **`annotation` (singular) and `annotations` (plural) are different fields.** `annotation` is the single orchestrator marker (defaults to `orchestrator:terraform`); `annotations` is the separate user-defined tagAnnotation list. This module manages both, at both nesting levels.
- ℹ️ **`id` is the DN** (`uni/infra/portauthpol-{name}`), computed by APIC at create. It is the value downstream policy-group modules consume by name or DN.
- ℹ️ **No parent DN variable.** Unlike tenant-scoped objects, this resource has no `parent_dn`/`tenant_dn` argument at all — it always lands at `uni/infra/portauthpol-{name}`, one fixed level under the fabric access-policy root.

## 🔑 Required APIC Roles & Privileges

Scope the caller's APIC login to the least privilege this module needs:

- **Create / delete an 802.1x port authentication interface policy:** the `admin` role, or a custom role with **write** privilege on the fabric-connectivity (or broader `infra`) policy domain — 802.1x interface policies live in the fabric access-policy tree, not inside a tenant's security domain.
- **Day-2 management:** can be delegated to a custom role **write**-scoped to fabric access-policy objects (the `infraInfra` subtree).
- **Referencing interface/port policy groups:** need **read** on this policy to bind it by name.

The module never sees a credential — authentication is a provider/caller concern supplied out of band (e.g. `ACI_USERNAME` / `ACI_PASSWORD`, or `ACI_PRIVATE_KEY` / `ACI_CERT_NAME` for signature-based auth).

## Cisco ACI Prerequisites

- A reachable Cisco APIC (`ACI_URL`), version 3.0(1k) or later, compatible with the `~> 2.20` provider, with the provider configured and authenticated by the caller.
- In production, the provider should be configured with `insecure = false` and proper CA trust — the provider's own default (`insecure = true`, skip TLS verification) is not a safe steady state.
- No parent object is required to exist first — the policy is created directly under the fabric-wide `uni/infra` container.
- If you set `admin_state = "enabled"`, an accessible RADIUS/AAA authentication server (or the fabric's configured 802.1x infrastructure) should be in place before ports begin enforcing authentication.
- A custom role scoped to fabric access-policy objects if you are delegating day-2 management away from `admin`.

## 📁 Module Structure

```
terraform-aci-dot1x-interface-policy/
├── providers.tf     # terraform{} + required_providers (aci ~> 2.20); no provider block
├── variables.tf     # the dot1x_interface_policy object — deeply typed, secure defaults, heredoc schema, validations
├── main.tf          # aci_dot1x_port_authentication_interface_policy.this (keystone) + nested configuration + metadata tail
├── outputs.tf       # id (the DN) first, then name
├── README.md        # this document
├── SCOPE.md         # cross-module contract (scope, consumes/emits, roles, prerequisites)
├── LICENSE          # MIT
└── .gitignore       # canonical library ignore set
```

## ⚙️ Quick Start

```hcl
# The caller configures the provider (authentication is out of band).
provider "aci" {
  # username / password, or private_key + cert_name for signature auth;
  # url = "https://apic.example.com"; set insecure = false in production.
}

module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name = "dot1x-disabled"
  }
}

output "dot1x_interface_policy_dn" {
  value = module.dot1x_interface_policy.id # pass this (or .name) to policy-group modules
}
```

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Typical source |
|---|---|---|
| `dot1x_interface_policy` | `object({...})` | caller (policy name + admin state + host mode + nested configuration + metadata tail) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | 802.1x port authentication interface policy DN (`uni/infra/portauthpol-{name}`) — primary reference | leaf-access-port-policy-group, leaf-access-bundle-policy-group — any module that wires an 802.1x relation |
| `name` | Policy name | policy-group modules that relate by name; composition / audit |

## 📚 Example Library

<details><summary><strong>1 · Minimal — 802.1x administratively disabled (secure defaults)</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name = "dot1x-disabled"
  }
}
```

> 💡 The minimal call creates the policy with `admin_state` left at the provider's `disabled` default — no port behavior changes until a policy group assigns this policy and it is explicitly enabled. `annotation` is preserved as `orchestrator:terraform`, so the object is identifiable as Terraform-managed in APIC.
</details>

<details><summary><strong>2 · 802.1x enabled with EAP authentication (single host)</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-eap-single-host"
    admin_state = "enabled"
    host_mode   = "single-host"
    description = "802.1x EAP authentication for single-endpoint access ports"
  }
}
```

> 🔒 `single-host` is the strictest host mode — exactly one authenticated endpoint per port. Pair it with `admin_state = "enabled"` for user-facing access ports where identity-based access control is required.
</details>

<details><summary><strong>3 · Multi-domain host mode for a port carrying a phone and a PC</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-voice-data"
    admin_state = "enabled"
    host_mode   = "multi-domain"
    description = "Voice and data domains authenticated independently on the same port"
  }
}
```

> ℹ️ `multi-domain` authenticates a data endpoint and a voice endpoint independently on the same port — the common pattern for a desk phone daisy-chained to a workstation.
</details>

<details><summary><strong>4 · Multi-auth host mode for a shared/unmanaged switch uplink</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-multi-auth"
    admin_state = "enabled"
    host_mode   = "multi-auth"
    description = "Independently authenticate every endpoint behind a hub or unmanaged switch"
  }
}
```

> ⚠️ `multi-auth` allows multiple endpoints on one port but authenticates each independently — use it only where a shared uplink is a known, accepted topology; it is the most permissive host mode.
</details>

<details><summary><strong>5 · Bypass authentication mode (MAB-style pass-through)</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-bypass"
    admin_state = "enabled"
    configuration = {
      authentication_mode = "bypass"
    }
    description = "Bypass EAP negotiation for endpoints that cannot supplicate"
  }
}
```

> ℹ️ `authentication_mode = "bypass"` skips the standard EAP exchange — reserve it for known device classes that cannot run an 802.1x supplicant, and prefer `"eap"` (the default) everywhere else.
</details>

<details><summary><strong>6 · Periodic re-authentication enabled</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-reauth-hourly"
    admin_state = "enabled"
    configuration = {
      reauthenticate           = true
      reauthentication_period  = "3600"
    }
    description = "Re-authenticate every hour to continuously verify endpoint identity"
  }
}
```

> 🔒 Periodic re-authentication limits how long a session survives after credentials are revoked or an endpoint is compromised — `reauthenticate` is a `bool` here and rendered to the provider's `"yes"`/`"no"` string.
</details>

<details><summary><strong>7 · Tightened supplicant/server timers for fast-fail environments</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-fast-fail"
    admin_state = "enabled"
    configuration = {
      server_timeout      = "10"
      supplicant_timeout  = "10"
      transmit_period     = "10"
    }
    description = "Shorter timers for kiosks that should fail closed quickly"
  }
}
```

> ℹ️ `server_timeout`, `supplicant_timeout`, and `transmit_period` are all string-typed by the provider but range-validated here (1-65535 seconds) at plan time.
</details>

<details><summary><strong>8 · Increased re-authentication and request retry ceilings</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-lossy-link"
    admin_state = "enabled"
    configuration = {
      maximum_requests                  = "5"
      maximum_reauthentication_requests = "5"
    }
    description = "More retries for links with intermittent packet loss"
  }
}
```

> ℹ️ `maximum_requests` (2-10) and `maximum_reauthentication_requests` (1-10) bound how many times the exchange retries before giving up — raise them only where the link genuinely warrants it.
</details>

<details><summary><strong>9 · Description and GUI alias</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-eap-single-host"
    name_alias  = "802.1x-Access-Ports"
    description = "Standard 802.1x EAP policy for internal access ports"
  }
}
```

> ℹ️ `name_alias` is a display alias shown in the APIC GUI; `name` remains the immutable identity encoded in the DN.
</details>

<details><summary><strong>10 · User metadata via the annotations (tagAnnotation) list — keystone and configuration levels</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name = "dot1x-eap-single-host"
    annotations = {
      "cost-center" = "CC-4021"
      "owner"       = "network-security"
    }
    configuration = {
      annotations = {
        "reviewed-by" = "security-team"
      }
    }
  }
}
```

> ℹ️ `annotations` exists at **both** nesting levels — the keystone's own tagAnnotation list and a separate one on the nested `configuration` object. Both are given as ergonomic `{ key = value }` maps.
</details>

<details><summary><strong>11 · Ownership and correlation keys</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name      = "dot1x-eap-single-host"
    owner_key = "cmdb-6620"
    owner_tag = "provisioned-by-network-automation"
  }
}
```

> ℹ️ `owner_key` and `owner_tag` let external systems correlate this object with their own records — neither carries security posture.
</details>

<details><summary><strong>12 · A fully-configured policy (all top-level and configuration fields)</strong></summary>

```hcl
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-full"
    admin_state = "enabled"
    host_mode   = "multi-domain"
    name_alias  = "802.1x-Full-Example"
    description = "Fully specified 802.1x policy"
    owner_key   = "cmdb-6620"
    owner_tag   = "network-automation"
    annotations = { "environment" = "production" }
    tags        = { "tier" = "access" }

    configuration = {
      authentication_mode                = "eap"
      maximum_reauthentication_requests  = "3"
      maximum_requests                   = "3"
      reauthenticate                     = true
      reauthentication_period            = "1800"
      server_timeout                     = "20"
      supplicant_timeout                 = "20"
      transmit_period                    = "20"
      annotations                        = { "reviewed-by" = "security-team" }
    }
  }
}
```

</details>

<details><summary><strong>13 · Least-privilege operating model (documentation variant)</strong></summary>

```hcl
# Configure the provider with a login scoped to fabric access-policy management —
# not a fabric-wide admin — for day-2 changes to an existing policy.
provider "aci" {
  # username    = "svc-fabric-access-admin"  # a custom role, write-scoped to
  #                                           # the infraInfra subtree
  # private_key = var.apic_private_key        # signature auth avoids login-rate limits
  # cert_name   = "terraform-cert"
  # url         = "https://apic.example.com"
  # insecure    = false
}

module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"
  dot1x_interface_policy = { name = "dot1x-eap-single-host" }
}
```

> 🔒 Creating fabric access policies does not require full fabric-wide `admin` — scope the login to a custom role with write on the `infraInfra` subtree. Prefer signature-based (X.509) auth for automation to avoid APIC login-rate thresholds.
</details>

<details><summary><strong>14 · Many 802.1x policy variants from one definition (caller-side for_each)</strong></summary>

```hcl
locals {
  dot1x_policies = {
    "dot1x-disabled"        = { name = "dot1x-disabled", admin_state = "disabled" }
    "dot1x-single-host"     = { name = "dot1x-single-host", admin_state = "enabled", host_mode = "single-host" }
    "dot1x-voice-data"      = { name = "dot1x-voice-data", admin_state = "enabled", host_mode = "multi-domain" }
  }
}

module "dot1x_interface_policies" {
  source   = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"
  for_each = local.dot1x_policies

  dot1x_interface_policy = each.value
}

output "dot1x_interface_policy_dns" {
  value = { for k, m in module.dot1x_interface_policies : k => m.id }
}
```

> 💡 Instantiate the module with `for_each` to manage a small set of 802.1x posture variants (disabled/single-host/voice-data) from a single, auditable map.
</details>

<details><summary><strong>15 · 🏗️ End-to-end composition — 802.1x interface policy → leaf access port policy group → leaf interface profile</strong></summary>

```hcl
provider "aci" {
  # configured + authenticated by the caller; insecure = false in production
}

# 1) The keystone 802.1x port authentication interface policy — a fabric access-policy leaf object.
module "dot1x_interface_policy" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-dot1x-interface-policy.git?ref=v1.0.0"

  dot1x_interface_policy = {
    name        = "dot1x-eap-single-host"
    admin_state = "enabled"
    host_mode   = "single-host"
    description = "Standard 802.1x EAP policy for user-facing access ports"
  }
}

# 2) A leaf access port policy group that relates to the 802.1x policy by name.
module "leaf_access_port_pg" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-access-port-policy-group.git?ref=v1.0.0"

  leaf_access_port_policy_group = {
    name = "user-access-pg"
    relation_to_dot1x_interface_policy = {
      dot1x_interface_policy_name = module.dot1x_interface_policy.name
    }
  }
}

# 3) A leaf interface profile that assigns the policy group to physical ports.
module "leaf_interface_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-aci-leaf-interface-profile.git?ref=v1.0.0"
  # leaf_interface_profile references module.leaf_access_port_pg.id for its port selectors
}

output "dot1x_interface_policy_dn" { value = module.dot1x_interface_policy.id }
```

> 🏗️ One 802.1x interface policy in; a fabric-wide, name-referenced port-authentication posture out. Every policy group that needs 802.1x control wires `module.dot1x_interface_policy.name` into its own 802.1x relation — the policy is the single source of identity for that posture.
</details>

## 📥 Inputs

| Name | Type | Required | Default | Description |
|---|---|:--:|---|---|
| `dot1x_interface_policy` | `object({...})` | ✅ | — | The 802.1x port authentication interface policy: `name` (required, immutable) plus `admin_state`, `host_mode`, the nested `configuration` object, and the metadata tail. |

<details><summary><strong>Full input schema (from <code>variables.tf</code>)</strong></summary>

```hcl
variable "dot1x_interface_policy" {
  type = object({
    name        = string                                     # REQUIRED, immutable (force-new), 1-64 chars
    admin_state = optional(string, "disabled")                # "disabled" or "enabled"
    host_mode   = optional(string, "single-host")              # single-host | multi-host | multi-domain | multi-auth

    configuration = optional(object({                                    # nested l2PortAuthPol child (nesting=single)
      authentication_mode                = optional(string, "eap")       # eap | bypass
      maximum_reauthentication_requests  = optional(string, "2")         # range 1-10
      maximum_requests                   = optional(string, "2")        # range 2-10
      reauthenticate                     = optional(bool, false)         # rendered as "yes"/"no"
      reauthentication_period            = optional(string, "3600")      # seconds, range 1-2147483
      server_timeout                     = optional(string, "30")        # seconds, range 1-65535
      supplicant_timeout                 = optional(string, "30")        # seconds, range 1-65535
      transmit_period                    = optional(string, "30")        # seconds, range 1-65535
      annotation                         = optional(string, "orchestrator:terraform") # separate from the keystone's own
      annotations                        = optional(map(string), {})     # separate tagAnnotation list on configuration
      tags                                = optional(map(string), {})    # separate tagTag list on configuration
    }), {})

    annotation  = optional(string, "orchestrator:terraform") # ACI annotation marker (kept identifiable)
    name_alias  = optional(string, null)                     # GUI display alias
    description = optional(string, null)                     # free-form description
    owner_key   = optional(string, null)                     # client correlation key
    owner_tag   = optional(string, null)                     # client correlation tag
    annotations = optional(map(string), {})                  # tagAnnotation {key,value} pairs as a {key = value} map
    tags        = optional(map(string), {})                  # tagTag {key,value} pairs as a {key = value} map
  })
  # validation: name is 1-64 chars and matches ^[a-zA-Z0-9_.:-]+$ (ACI naming rules)
  # validation: admin_state is one of "disabled", "enabled"
  # validation: host_mode is one of "single-host", "multi-host", "multi-domain", "multi-auth"
  # validation: configuration.authentication_mode is one of "eap", "bypass"
  # validation: configuration numeric timer/count fields are range-checked (see variables.tf)
}
```

</details>

## 🧾 Outputs

| Output | Description | Notes |
|---|---|---|
| `id` | 802.1x port authentication interface policy Distinguished Name (`uni/infra/portauthpol-{name}`) | Primary cross-module reference. |
| `name` | Policy name | Used by policy-group modules that relate by name. |

## 🧠 Architecture Notes

- **One keystone, no children.** `aci_dot1x_port_authentication_interface_policy.this` is the single resource. The policy is a leaf object in the fabric access-policy tree; the objects that consume it (interface/port policy groups) are owned by their own modules and reference this policy by name — keeping this module small and composable.
- **No parent DN by design.** The live provider schema exposes no `parent_dn`/`tenant_dn` argument for this resource — it always lands at `uni/infra/portauthpol-{name}`, so this module takes no parent-DN input at all, unlike tenant-scoped modules.
- **A nested object with its own metadata tail.** `configuration` is a single-nesting typed attribute holding the authentication mode, timers, and re-authentication behavior — and it carries a **separate** `annotation` / `annotations` / `tags` from the keystone's own. Both levels are converted from ergonomic `{ key = value }` maps to the provider's `[{ key, value }]` list form independently in `main.tf`.
- **Bool-as-yes/no at the nested level.** `configuration.reauthenticate` is a `"yes"`/`"no"` string in the provider schema; this module accepts it as `bool` from callers and renders the string only in `main.tf`, keeping the caller-facing type idiomatic Terraform.
- **String-typed but range-validated.** The numeric `configuration` fields (`maximum_reauthentication_requests`, `maximum_requests`, `reauthentication_period`, `server_timeout`, `supplicant_timeout`, `transmit_period`) are `string` in the live schema (the ACI SDK's convention), but each carries a `validation` block that regex-checks digits-only and range-checks the numeric value at plan time — catching a bad timer before apply, not after.
- **Unmanaged when empty.** When `annotations` / `tags` are empty (at either nesting level) the module passes `null` rather than an empty list, so it never fights provider-computed state or produces a spurious diff.
- **Immutable identity.** `dot1x_interface_policy.name` is force-new: a rename destroys and recreates the policy. The `validation` blocks reject names that violate the ACI length/character rules, enum values outside the confirmed sets, and out-of-range timer/count values — all at plan time, not apply time.
- **Secure by omission.** The minimal call preserves the `orchestrator:terraform` annotation and leaves `admin_state` at the provider's `disabled` default, `host_mode` at `single-host`, and every `configuration` field at its own provider default — nothing permissive is created by default.

## 🧱 Design Principles

| Concern | Secure default | How to opt out (deliberately) |
|---|---|---|
| `dot1x_interface_policy.annotation` | `orchestrator:terraform` — Terraform-managed objects stay identifiable in APIC | Extend the marker (e.g. add a team suffix); do not blank it. |
| `dot1x_interface_policy.admin_state` | `disabled` — matches the provider default; no silent posture change | Set `"enabled"` explicitly once a policy group is ready to enforce it. |
| `dot1x_interface_policy.host_mode` | `single-host` — the strictest endpoints-per-port model | Widen to `multi-domain`/`multi-auth`/`multi-host` only for known topologies. |
| `configuration.authentication_mode` | `eap` — the standard, most secure exchange | Use `bypass` only for device classes that cannot supplicate. |
| `configuration.reauthenticate` | `false` (`"no"`) — matches the provider default | Enable for continuous identity verification on sensitive ports. |
| `annotations` / `tags` (both levels) | `{}` — no user metadata managed, no spurious diffs | Populate the maps explicitly. |
| Transport (provider) | This suite instructs callers to set `insecure = false` with CA trust | The provider default is `insecure = true`; do not keep it as a steady state. |
| Secrets | None accepted or emitted | n/a — the policy carries no secret material; credentials are provider config. |

## 🚀 Runbook

```bash
# From the module directory (offline, no credentials, no backend):
terraform init -backend=false
terraform validate
terraform fmt -check
```

- Pin the module by immutable tag: `?ref=v1.0.0` — never a branch.
- This module is plan-only from the library's perspective. A human runs `terraform plan` / `apply` against a sub-production APIC from their own pipeline, with a login scoped to the permissions above. No cloud apply happens here.

## 🧪 Testing

The offline proof gate for this module:

- ✅ `terraform validate` — parses the module, resolves the `dot1x_interface_policy` object type (including the nested `configuration` object), runs the `name`, enum, and numeric-range validations, and confirms every argument exists in the provider schema.
- ✅ `terraform fmt -check` — canonical formatting.
- ⛔ **Not exercised offline** (only a real `plan` / `apply` against an APIC covers these): APIC-side name-collision checks, the computed DN returned as `id`, whether a downstream policy group's relation to this policy resolves correctly, and whether an actual 802.1x exchange succeeds against a live RADIUS/AAA server.

## 💬 Example Output

```text
$ terraform output
id   = "uni/infra/portauthpol-dot1x-eap-single-host"
name = "dot1x-eap-single-host"
```

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `dot1x_interface_policy.name must be 1-64 characters` | Name is empty or too long | Use a 1-64 character name. |
| `dot1x_interface_policy.name may contain only letters, digits, and the characters _ . : -` | Name has spaces or unsupported characters | Remove spaces/special characters (ACI naming rules). |
| `dot1x_interface_policy.admin_state must be one of: disabled, enabled` | `admin_state` set to a value outside the closed enum | Use exactly `"disabled"` or `"enabled"`. |
| `dot1x_interface_policy.host_mode must be one of: single-host, multi-host, multi-domain, multi-auth` | `host_mode` set to a value outside the closed enum | Use one of the four documented host modes. |
| `dot1x_interface_policy.configuration.authentication_mode must be one of: eap, bypass` | `configuration.authentication_mode` set to an unsupported value | Use exactly `"eap"` or `"bypass"`. |
| `...maximum_reauthentication_requests must be a whole number in the range 1-10` (or similar for another timer field) | A `configuration` timer/count field is non-numeric or out of range | Set a digits-only string within the documented range. |
| Changing `name` wants to destroy/recreate the policy | `dot1x_interface_policy.name` is immutable (force-new) | Treat a rename as a migration; update any policy-group relation that references the old name. |
| `Post ... 401` / authentication error | Provider not configured or wrong credentials | Configure the `aci` provider with valid credentials and `url`; prefer signature auth for automation. |
| TLS verification error against the APIC | `insecure = false` (correct) but no CA trust | Install the APIC's CA chain in the caller's trust store rather than reverting to `insecure = true`. |

## 🔗 Related Docs

- Cisco ACI provider — [`aci_dot1x_port_authentication_interface_policy`](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs/resources/dot1x_port_authentication_interface_policy)
- Cisco ACI provider — [provider configuration & authentication](https://registry.terraform.io/providers/CiscoDevNet/aci/latest/docs)
- Cisco APIC object model — class `l2PortAuthPol` (the 802.1x port authentication interface policy).
- Sibling modules: `terraform-aci-cdp-interface-policy`, `terraform-aci-mcp-interface-policy`, `terraform-aci-poe-interface-policy`, `terraform-aci-leaf-access-port-policy-group`, `terraform-aci-leaf-access-bundle-policy-group`.
- This module's `SCOPE.md` — the cross-module contract.

---

> 💙 *"Infrastructure as Code should be standardized, consistent, and secure."*
