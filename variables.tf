variable "virtual_network_gateway_connections" {
  description = <<EOT
Map of virtual_network_gateway_connections, attributes below
Required:
    - location
    - name
    - resource_group_name
    - type
    - virtual_network_gateway_id
Optional:
    - authorization_key
    - authorization_key_key_vault_id (with authorization_key_key_vault_secret_name, reads authorization_key from Key Vault instead)
    - authorization_key_key_vault_secret_name (with authorization_key_key_vault_id, reads authorization_key from Key Vault instead)
    - bgp_enabled
    - connection_mode
    - connection_protocol
    - dpd_timeout_seconds
    - egress_nat_rule_ids
    - express_route_circuit_id
    - express_route_gateway_bypass
    - ingress_nat_rule_ids
    - local_azure_ip_address_enabled
    - local_network_gateway_id
    - peer_virtual_network_gateway_id
    - private_link_fast_path_enabled
    - routing_weight
    - shared_key
    - shared_key_key_vault_id (with shared_key_key_vault_secret_name, reads shared_key from Key Vault instead)
    - shared_key_key_vault_secret_name (with shared_key_key_vault_id, reads shared_key from Key Vault instead)
    - tags
    - use_policy_based_traffic_selectors
    - custom_bgp_addresses (block):
        - primary (required)
        - secondary (optional)
    - ipsec_policy (block):
        - dh_group (required)
        - ike_encryption (required)
        - ike_integrity (required)
        - ipsec_encryption (required)
        - ipsec_integrity (required)
        - pfs_group (required)
        - sa_datasize (optional)
        - sa_lifetime (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - traffic_selector_policy (block):
        - local_address_cidrs (required)
        - remote_address_cidrs (required)
EOT

  type = map(object({
    location                                = string
    name                                    = string
    resource_group_name                     = string
    type                                    = string
    virtual_network_gateway_id              = string
    authorization_key                       = optional(string)
    authorization_key_key_vault_id          = optional(string)
    authorization_key_key_vault_secret_name = optional(string)
    bgp_enabled                             = optional(bool)
    connection_mode                         = optional(string)
    connection_protocol                     = optional(string)
    dpd_timeout_seconds                     = optional(number)
    egress_nat_rule_ids                     = optional(set(string))
    express_route_circuit_id                = optional(string)
    express_route_gateway_bypass            = optional(bool)
    ingress_nat_rule_ids                    = optional(set(string))
    local_azure_ip_address_enabled          = optional(bool)
    local_network_gateway_id                = optional(string)
    peer_virtual_network_gateway_id         = optional(string)
    private_link_fast_path_enabled          = optional(bool)
    routing_weight                          = optional(number)
    shared_key                              = optional(string)
    shared_key_key_vault_id                 = optional(string)
    shared_key_key_vault_secret_name        = optional(string)
    tags                                    = optional(map(string))
    use_policy_based_traffic_selectors      = optional(bool)
    custom_bgp_addresses = optional(object({
      primary   = string
      secondary = optional(string)
    }))
    ipsec_policy = optional(object({
      dh_group         = string
      ike_encryption   = string
      ike_integrity    = string
      ipsec_encryption = string
      ipsec_integrity  = string
      pfs_group        = string
      sa_datasize      = optional(number)
      sa_lifetime      = optional(number)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    traffic_selector_policy = optional(list(object({
      local_address_cidrs  = list(string)
      remote_address_cidrs = list(string)
    })))
  }))
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        (v.authorization_key_key_vault_id == null) == (v.authorization_key_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both authorization_key_key_vault_id and authorization_key_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        (v.shared_key_key_vault_id == null) == (v.shared_key_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both shared_key_key_vault_id and shared_key_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        contains(["ExpressRoute", "IPsec", "Vnet2Vnet"], v.type)
      )
    ])
    error_message = "must be one of: \"ExpressRoute\", \"IPsec\", \"Vnet2Vnet\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        can(regex("^(/[^/]+/[^/]+)+$", v.virtual_network_gateway_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.authorization_key == null || (length(v.authorization_key) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.express_route_circuit_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.express_route_circuit_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.egress_nat_rule_ids == null || (alltrue([for x in v.egress_nat_rule_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ingress_nat_rule_ids == null || (alltrue([for x in v.ingress_nat_rule_ids : can(regex("^(/[^/]+/[^/]+)+$", x))]))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.peer_virtual_network_gateway_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.peer_virtual_network_gateway_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.local_network_gateway_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.local_network_gateway_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.routing_weight == null || (v.routing_weight >= 0 && v.routing_weight <= 32000)
      )
    ])
    error_message = "must be between 0 and 32000"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.connection_protocol == null || (contains(["IKEv1", "IKEv2"], v.connection_protocol))
      )
    ])
    error_message = "must be one of: \"IKEv1\", \"IKEv2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.connection_mode == null || (contains(["Default", "InitiatorOnly", "ResponderOnly"], v.connection_mode))
      )
    ])
    error_message = "must be one of: \"Default\", \"InitiatorOnly\", \"ResponderOnly\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ipsec_policy == null || (contains(["DHGroup1", "DHGroup14", "DHGroup2", "DHGroup24", "DHGroup2048", "ECP384", "ECP256", "None"], v.ipsec_policy.dh_group))
      )
    ])
    error_message = "must be one of: \"DHGroup1\", \"DHGroup14\", \"DHGroup2\", \"DHGroup24\", \"DHGroup2048\", \"ECP384\", \"ECP256\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ipsec_policy == null || (contains(["AES192", "AES128", "AES256", "DES", "DES3", "GCMAES128", "GCMAES256"], v.ipsec_policy.ike_encryption))
      )
    ])
    error_message = "must be one of: \"AES192\", \"AES128\", \"AES256\", \"DES\", \"DES3\", \"GCMAES128\", \"GCMAES256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ipsec_policy == null || (contains(["GCMAES128", "GCMAES256", "MD5", "SHA1", "SHA384", "SHA256"], v.ipsec_policy.ike_integrity))
      )
    ])
    error_message = "must be one of: \"GCMAES128\", \"GCMAES256\", \"MD5\", \"SHA1\", \"SHA384\", \"SHA256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ipsec_policy == null || (contains(["AES192", "AES128", "AES256", "DES", "DES3", "GCMAES192", "GCMAES128", "GCMAES256", "None"], v.ipsec_policy.ipsec_encryption))
      )
    ])
    error_message = "must be one of: \"AES192\", \"AES128\", \"AES256\", \"DES\", \"DES3\", \"GCMAES192\", \"GCMAES128\", \"GCMAES256\", \"None\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ipsec_policy == null || (contains(["GCMAES192", "GCMAES128", "GCMAES256", "MD5", "SHA1", "SHA256"], v.ipsec_policy.ipsec_integrity))
      )
    ])
    error_message = "must be one of: \"GCMAES192\", \"GCMAES128\", \"GCMAES256\", \"MD5\", \"SHA1\", \"SHA256\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ipsec_policy == null || (contains(["ECP384", "ECP256", "None", "PFSMM", "PFS1", "PFS14", "PFS2", "PFS24", "PFS2048"], v.ipsec_policy.pfs_group))
      )
    ])
    error_message = "must be one of: \"ECP384\", \"ECP256\", \"None\", \"PFSMM\", \"PFS1\", \"PFS14\", \"PFS2\", \"PFS24\", \"PFS2048\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ipsec_policy == null || (v.ipsec_policy.sa_datasize == null || (v.ipsec_policy.sa_datasize >= 0 && v.ipsec_policy.sa_datasize <= 2147483647))
      )
    ])
    error_message = "must be between 0 and 2147483647"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.ipsec_policy == null || (v.ipsec_policy.sa_lifetime == null || (v.ipsec_policy.sa_lifetime >= 300))
      )
    ])
    error_message = "must be at least 300"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_network_gateway_connections : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

