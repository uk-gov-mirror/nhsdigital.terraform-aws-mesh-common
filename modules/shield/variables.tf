variable "app_name" {
  description = "Prefix for the shield protection name"
  type        = string
}

variable "account_name" {
  description = "Name of the account where the shield protection is being applied, e.g. dev, nonprod, prod"
  type        = string
}

variable "arns_to_protect" {
  description = "Map of name to arn to be protected with shield"
  type        = map(string)
  default     = {}
}

variable "event_bridge_to_csoc_role_arn" {
  description = "ARN of the IAM role that allows EventBridge to send events to the CSOC/Audit account"
  type        = string
}

variable "csoc_account_id" {
  description = "Account ID of the CSOC/Audit account"
  type        = string
}
