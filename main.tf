# --- PROVIDER & DATA SOURCES ---

provider "azurerm" {
  features {}
  subscription_id = "a8acef95-315f-4c2d-a2fe-bdae575675b3"
}

# Retrieves the current authenticated user's tenant ID
data "azurerm_client_config" "current" {}

# Generates a random suffix to ensure globally unique resource names
resource "random_string" "suffix" {
  length  = 8
  special = false
  upper   = false
}

# --- 1. RESOURCE GROUP ---

resource "azurerm_resource_group" "rg" {
  # Naming: rg-dev-mlops-random
  name     = "rg-${var.environment}-mlops-${random_string.suffix.result}"
  location = var.location 
  
  tags = {
    project_tag   = var.project_tag
    environment   = var.environment
    resource_type = "foundation"
  }
}

# --- 2. AZURE KEY VAULT (Security Dependency) ---

resource "azurerm_key_vault" "kv" {
  name                = "kv-telecom-rag-${random_string.suffix.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"
  soft_delete_retention_days = 7

  tags = {
    project_tag = var.project_tag
    environment = var.environment
    resource_type = "security"
  }
}

# --- 3. STORAGE ACCOUNT (Data Dependency) ---

resource "azurerm_storage_account" "sa" {
  # Naming: satelecomrag-random
  name                     = "satelecomrag${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = var.storage_replication_type
  account_kind             = "StorageV2"
  
  tags = {
    project_tag = var.project_tag
    environment = var.environment
    resource_type = "ml_storage"
  }
}

# --- 4. APPLICATION INSIGHTS (Monitoring Dependency) ---

resource "azurerm_application_insights" "ai" {
  # Naming: appi-dev-rag-random
  name                = "appi-${var.environment}-rag-${random_string.suffix.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  application_type    = "web"
  
  tags = {
    project_tag = var.project_tag
    environment = var.environment
    resource_type = "monitoring"
  }
}

# --- 5. AZURE MACHINE LEARNING WORKSPACE (MLOps Hub) ---

resource "azurerm_machine_learning_workspace" "ml_ws" {
  # Naming: mlw-telecom-rag-random
  name                          = "mlw-telecom-rag-${random_string.suffix.result}"
  location                      = azurerm_resource_group.rg.location
  resource_group_name           = azurerm_resource_group.rg.name
  
  # Linking all required dependencies using their .id attributes
  application_insights_id       = azurerm_application_insights.ai.id
  key_vault_id                  = azurerm_key_vault.kv.id
  storage_account_id            = azurerm_storage_account.sa.id
  
  sku_name                      = var.ml_workspace_sku

  tags = {
    project_tag = var.project_tag
    environment = var.environment
    resource_type = "mlops_hub"
  }
  
  # --- FIX: ADD THIS IDENTITY BLOCK ---
  identity {
    type = "SystemAssigned" # Azure will automatically create a managed identity for the workspace
  }
}
