variable "kubernetes_fleet_update_strategies" {
  description = <<EOT
Map of kubernetes_fleet_update_strategies, attributes below
Required:
    - kubernetes_fleet_manager_id
    - name
    - stage (block):
        - after_stage_wait_in_seconds (optional)
        - group (required, block):
            - name (required)
        - name (required)
Optional:
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    kubernetes_fleet_manager_id = string
    name                        = string
    stage = list(object({
      after_stage_wait_in_seconds = optional(number)
      group = list(object({
        name = string
      }))
      name = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_fleet_update_strategies : (
        length(v.stage) >= 1
      )
    ])
    error_message = "Each stage list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_fleet_update_strategies : (
        alltrue([for item in v.stage : (length(item.group) >= 1)])
      )
    ])
    error_message = "Each group list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_fleet_update_strategies : (
        alltrue([for item in v.stage : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.kubernetes_fleet_update_strategies : (
        alltrue([for item in v.stage : (alltrue([for item in item.group : (length(item.name) > 0)]))])
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

