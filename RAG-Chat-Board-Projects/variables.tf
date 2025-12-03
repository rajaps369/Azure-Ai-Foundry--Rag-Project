variable "subscription_id" {
  type = string
}
variable "tenant_id" {
  type = string
}

variable "prefix" {
  type        = string
  default     = "RAG01"
  description = "Prefix for naming"
}

variable "rg_name" {
  type        = string
  default     = "AML_RG01"
  description = "Resource group name"
}

variable "location" {
  type        = string
  default     = "sweden central"
  description = "Primary Azure region"
}

variable "storage_account_name" {
  type        = string
  default     = "ragchatboardsa"
  description = "Storage account name (globally unique, lower case)"
}

variable "aml_workspace_name" {
  type        = string
  default     = "AMLWS01"
}

variable "aml_compute_name" {
  type        = string
  default     = "Compute-Rag01"
}

variable "env" {
  type    = string
  default = "prod"
}

variable "openai_location" {
  type        = string
  default     = "eastus"
  description = "Region supporting Azure OpenAI"
}


variable "project_tag" {
  type        = string
  default     = "02dec2025"
}