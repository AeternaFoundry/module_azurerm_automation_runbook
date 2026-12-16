variable "automation_runbooks" {
  description = <<EOT
Map of automation_runbooks, attributes below
Required:
    - automation_account_name
    - location
    - log_progress
    - log_verbose
    - name
    - resource_group_name
    - runbook_type
Optional:
    - content
    - description
    - log_activity_trace_level
    - runtime_environment_name
    - tags
    - draft (block):
        - content_link (optional, block):
            - hash (optional, block):
                - algorithm (required)
                - value (required)
            - uri (required)
            - version (optional)
        - edit_mode_enabled (optional)
        - output_types (optional)
        - parameters (optional, block):
            - default_value (optional)
            - key (required)
            - mandatory (optional)
            - position (optional)
            - type (required)
    - job_schedule (block):
        - job_schedule_id (optional)
        - parameters (optional)
        - run_on (optional)
        - schedule_name (optional)
    - publish_content_link (block):
        - hash (optional, block):
            - algorithm (required)
            - value (required)
        - uri (required)
        - version (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    automation_account_name  = string
    location                 = string
    log_progress             = bool
    log_verbose              = bool
    name                     = string
    resource_group_name      = string
    runbook_type             = string
    content                  = optional(string)
    description              = optional(string)
    log_activity_trace_level = optional(number)
    runtime_environment_name = optional(string)
    tags                     = optional(map(string))
    draft = optional(object({
      content_link = optional(object({
        hash = optional(object({
          algorithm = string
          value     = string
        }))
        uri     = string
        version = optional(string)
      }))
      edit_mode_enabled = optional(bool)
      output_types      = optional(list(string))
      parameters = optional(list(object({
        default_value = optional(string)
        key           = string
        mandatory     = optional(bool)
        position      = optional(number)
        type          = string
      })))
    }))
    job_schedule = optional(list(object({
      job_schedule_id = optional(string)
      parameters      = optional(map(string))
      run_on          = optional(string)
      schedule_name   = optional(string)
    })))
    publish_content_link = optional(object({
      hash = optional(object({
        algorithm = string
        value     = string
      }))
      uri     = string
      version = optional(string)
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
      for k, v in var.automation_runbooks : (
        can(regex("^[0-9a-zA-Z][-_0-9a-zA-Z]{0,62}$", v.name))
      )
    ])
    error_message = "The name can contain only letters, numbers, underscores and dashes. The name must begin with a letter. The name must be less than 64 characters."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        can(regex("^[0-9a-zA-Z][-0-9a-zA-Z]{4,48}[0-9a-zA-Z]$", v.automation_account_name))
      )
    ])
    error_message = "The account name must start with a letter or number.  The account name can contain letters, numbers, and dashes. The final character must be a letter or a number. The account name length must be from 6 to 50 characters."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        contains(["Graph", "GraphPowerShell", "GraphPowerShellWorkflow", "PowerShell", "PowerShell72", "PowerShellWorkflow", "Python", "Python3", "Python2", "Script"], v.runbook_type)
      )
    ])
    error_message = "must be one of: \"Graph\", \"GraphPowerShell\", \"GraphPowerShellWorkflow\", \"PowerShell\", \"PowerShell72\", \"PowerShellWorkflow\", \"Python\", \"Python3\", \"Python2\", \"Script\""
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.content == null || (length(v.content) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.job_schedule == null || alltrue([for item in v.job_schedule : (item.schedule_name == null || (can(regex("^[^<>*%&:\\\\?.+/]{0,127}[^<>*%&:\\\\?.+/\\s]$", item.schedule_name))))])
      )
    ])
    error_message = "The name length must be from 1 to 128 characters. The name cannot contain special characters < > * % & : \\ ? . + / and cannot end with a whitespace character."
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.draft == null || (v.draft.output_types == null || (alltrue([for x in v.draft.output_types : length(x) > 0])))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.draft == null || (v.draft.parameters == null || alltrue([for item in v.draft.parameters : (length(item.key) > 0)]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.draft == null || (v.draft.parameters == null || alltrue([for item in v.draft.parameters : (length(item.type) > 0)]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.draft == null || (v.draft.parameters == null || alltrue([for item in v.draft.parameters : (item.position == null || (item.position >= 0))]))
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.draft == null || (v.draft.parameters == null || alltrue([for item in v.draft.parameters : (item.default_value == null || (length(item.default_value) > 0))]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.log_activity_trace_level == null || (v.log_activity_trace_level >= 0)
      )
    ])
    error_message = "must be at least 0"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.runtime_environment_name == null || (length(v.runtime_environment_name) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.automation_runbooks : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

