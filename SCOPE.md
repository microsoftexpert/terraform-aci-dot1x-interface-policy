# SCOPE.md — terraform-aci-dot1x-interface-policy

## Design intent

This module manages a single Cisco ACI **802.1x port authentication interface policy**
(`aci_dot1x_port_authentication_interface_policy`, class `l2PortAuthPol`, DN
`uni/infra/portauthpol-{name}`) — a fabric access (infrastructure) policy that controls IEEE 802.1x
port-based network access control on the fabric ports it is assigned to. The policy owns no configuration
beyond its own identity, administrative state, host mode, a nested timer/mode `configuration` object, and
its metadata tail; its purpose is to be referenced by name from interface/port policy groups elsewhere in
the access-policy model. This module keeps that policy small, identifiable (the `orchestrator:terraform`
annotation is preserved), and secure by default, and emits the policy DN for downstream reference.

## In scope

- `aci_dot1x_port_authentication_interface_policy.this` — the 802.1x port authentication interface policy
  (single keystone). Includes `admin_state`, `host_mode`, the nested `configuration` object (authentication
  mode, re-authentication behavior, and the supplicant/server timers), the metadata tail (`annotation`,
  `name_alias`, `description`, `owner_key`, `owner_tag`), and the `annotations` / `tags` key-value lists —
  both at the keystone level and, separately, on the nested `configuration` object.

## Out of scope / consumed by DN

- The **fabric** itself (`uni/infra`) is not managed here — the policy is created directly under it and
  takes no parent DN variable.
- **Interface/port policy groups** (leaf access port policy group, leaf access bundle policy group, etc.)
  that bind this policy to physical interfaces are owned by their own modules; they consume this module's
  `id` (DN) or `name` output as their 802.1x-policy relation input.
- Any external RADIUS/AAA authentication server the exchange terminates against is provisioned and owned
  elsewhere (e.g. an AAA/RADIUS provider module) and is never a concern of this policy.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `dot1x_interface_policy` | `object({ name, admin_state, host_mode, configuration, annotation, name_alias, description, owner_key, owner_tag, annotations, tags })` | caller |

The 802.1x port authentication interface policy is a fabric-infrastructure object — it takes **no** parent
DN (it is created directly under `uni/infra`), and it never takes credentials or the APIC URL (those are
provider/caller configuration).

## 🔑 Required APIC Roles & Privileges

- **Create / delete an 802.1x port authentication interface policy:** the `admin` role, or a custom role
  with **write** privilege on the `fabric-connectivity` (or broader `infra`) policy domain — 802.1x
  interface policies live in the fabric access-policy tree, not inside a tenant's security domain.
- **Day-2 management:** may be delegated to a custom role scoped to **write** on fabric access-policy
  objects (`infraInfra` subtree).
- **Referencing interface/port policy groups:** need **read** on this policy to bind it by name.

## Cisco ACI Prerequisites

- A reachable APIC (`ACI_URL`), version 3.0(1k) or later (the minimum version this resource requires), and
  compatible with the `~> 2.20` provider, configured and authenticated by the caller (never in this module).
- In production, the provider set with `insecure = false` and proper CA trust (the provider default
  `insecure = true` is not a safe steady state).
- No parent object is required to exist first — the policy is created directly under the fabric-wide
  `uni/infra` container.
- If `admin_state` is set to `"enabled"`, an accessible RADIUS/AAA authentication server (or the fabric's
  configured 802.1x infrastructure) should be in place before ports begin enforcing authentication.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | 802.1x port authentication interface policy DN (`uni/infra/portauthpol-{name}`) | interface/port policy group modules (leaf access port policy group, leaf access bundle policy group) |
| `name` | Policy name | composition / audit |

## Provider gotchas

- `name` is immutable (force-new) — a change replaces the policy; any policy group still referencing it by
  name is affected on the next apply.
- `admin_state` and `host_mode` are closed enums confirmed against the live provider's validator errors:
  `admin_state` is `"disabled"` or `"enabled"` (provider default `"disabled"`); `host_mode` is one of
  `"single-host"`, `"multi-host"`, `"multi-domain"`, `"multi-auth"` (provider default `"single-host"`).
- The nested `configuration` object is a single-nesting typed attribute (assigned with `=`, not an HCL
  block) and carries its **own**, separate `annotation` / `annotations` / `tags` fields distinct from the
  keystone's — both levels are managed by this module.
- `configuration.authentication_mode` is a closed enum confirmed the same way: `"eap"` or `"bypass"`
  (provider default `"eap"`).
- `configuration.reauthenticate` is expressed by the provider as the string `"yes"`/`"no"`; this module
  surfaces it to callers as `bool` and renders the string in `main.tf`.
- The numeric `configuration` fields (`maximum_reauthentication_requests`, `maximum_requests`,
  `reauthentication_period`, `server_timeout`, `supplicant_timeout`, `transmit_period`) are all typed
  `string` by the live provider schema (ACI's SDK convention for numeric attributes); this module validates
  each against its documented range at plan time and passes the string through unchanged.
- `aci_dot1x_port_authentication_interface_policy` is a migrated (plugin-framework) resource: `annotations`
  / `tags` (at both nesting levels) are typed `{key, value}` lists.
- `annotation` (singular, the orchestrator marker) and `annotations` (plural, the tagAnnotation list) are
  distinct fields — both are managed here, at both the keystone and the nested `configuration` level.
- Password authentication is subject to APIC login-rate thresholds; signature-based (X.509) auth is
  preferred for automation.

## Design decisions

- Per this module suite's standalone-keystone convention, the single resource is
  `aci_dot1x_port_authentication_interface_policy.this` and the policy `id` (its DN) is emitted first for
  cross-module wiring.
- Per this suite's secure-by-default convention, the minimal call preserves the `orchestrator:terraform`
  annotation, leaves `admin_state` at the provider's `disabled` default (no behavior change until explicitly
  enabled), leaves `host_mode` and every `configuration` field at the provider's own defaults, and manages
  no user metadata — nothing permissive by omission.
- Per this suite's type-is-the-contract convention, `annotations` / `tags` (at both nesting levels) are
  accepted as `{key = value}` maps (unique keys by construction) and converted to the provider's list shape;
  `name` is length/character validated; `admin_state`, `host_mode`, and
  `configuration.authentication_mode` are enum-validated against the live provider schema; and the numeric
  `configuration` timer/count fields are range-validated at plan time despite being string-typed.
- Per this suite's bool-as-yes/no convention, `configuration.reauthenticate` is surfaced as `bool` and
  rendered to the provider's `"yes"`/`"no"` string in `main.tf`.
- Per this suite's scope convention, the policy takes no parent DN (it is a fabric/access-scoped object
  directly under `uni/infra`) and no provider configuration — authentication is the caller's concern.
