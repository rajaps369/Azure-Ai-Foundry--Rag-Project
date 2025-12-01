# 1. Location Variable: Azure Region for deployment
variable "location" {
  description = "The Azure region where all resources will be deployed."
  type        = string
  default     = "eastus"
}

# 2. Project Environment: Used as a prefix for resource naming
variable "environment" {
  description = "The deployment environment (e.g., dev, test, prod)."
  type        = string
  default     = "dev" # Change this to 'prod' or 'staging' as needed
}

# 3. Project Tag: Used for tagging all resources (01dec2025)
variable "project_tag" {
  description = "A unique tag to identify resources created for this specific project iteration."
  type        = string
  default     = "01dec2025"
}

# 4. Storage Account SKU: Controls redundancy and cost
variable "storage_replication_type" {
  description = "The replication type for the Storage Account (e.g., LRS, GRS)."
  type        = string
  default     = "LRS" # Local Redundancy (cheapest for dev/test)
}

# 5. SKU for Azure ML Workspace: Controls features and cost
variable "ml_workspace_sku" {
  description = "The SKU for the Azure Machine Learning Workspace (e.g., Basic, Standard, Enterprise)."
  type        = string
  default     = "Basic"
}

