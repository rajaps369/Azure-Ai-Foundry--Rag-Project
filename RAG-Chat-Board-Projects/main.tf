
provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
}

########################################
# 1. Resource Group
########################################

resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = var.location
}

########################################
# 2. Storage for raw PDFs
########################################

resource "azurerm_storage_account" "sa" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "pdf_container" {
  name                  = "dst-data"
  storage_account_name = azurerm_storage_account.sa.name
  container_access_type = "private"
}

########################################
# 3. Log Analytics + App Insights
########################################

resource "azurerm_log_analytics_workspace" "law" {
  name                = "${var.prefix}-log"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_application_insights" "appi" {
  name                = "${var.prefix}-appi"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  workspace_id        = azurerm_log_analytics_workspace.law.id
  application_type    = "web"
}

########################################
# 4. Key Vault
########################################

resource "azurerm_key_vault" "kv" {
  name                       = "${var.prefix}kv"
  location                   = azurerm_resource_group.rg.location
  resource_group_name        = azurerm_resource_group.rg.name
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  purge_protection_enabled   = true
  soft_delete_retention_days = 7
}

########################################
# 5. Container Registry
########################################

resource "azurerm_container_registry" "acr" {
  name                = "${var.prefix}acr"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = false
}

########################################
# 6. Azure Machine Learning Workspace
########################################

resource "azurerm_machine_learning_workspace" "aml" {
  name                = var.aml_workspace_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  application_insights_id = azurerm_application_insights.appi.id
  key_vault_id            = azurerm_key_vault.kv.id
  storage_account_id      = azurerm_storage_account.sa.id
  container_registry_id   = azurerm_container_registry.acr.id

  identity {
    type = "SystemAssigned"
  }

  sku_name = "Basic"

  tags = {
    env = var.env
  }
}

########################################
# 7. AML Compute Cluster
########################################

#resource "azurerm_machine_learning_compute_cluster" "aml_cluster" {
 # name                          = Compute-Rag01
 # location                      = azurerm_resource_group.rg.location
 # machine_learning_workspace_id = azurerm_machine_learning_workspace.aml.id

  #vm_size     = "Standard_DS3_v2" # adjust GPU/CPU size
  #vm_priority = "LowPriority"

  #scale_settings {
   # min_node_count                  = 0
    #max_node_count                  = 1
    #scale_down_nodes_after_idle_duration = "PT5M"
  #}
#}

########################################
# Azure OpenAI (Cognitive Account)
########################################

resource "azurerm_cognitive_account" "openai" {
  name                = "${var.prefix}-aoai"
  location            = "eastus"                # FIXED REGION
  resource_group_name = azurerm_resource_group.rg.name
  kind                = "OpenAI"
  sku_name            = "S0"
}

########################################
# Azure OpenAI Deployments
########################################
# Embedding Deployment

resource "azurerm_cognitive_deployment" "embedding" {
  name                 = "text-embedding-3-small"
  cognitive_account_id = azurerm_cognitive_account.openai.id

  model {
    format  = "OpenAI"
    name    = "text-embedding-3-small"
    version = "1"
  }

  sku {
    name = "Standard"
  }
}


# Chat Deployment

resource "azurerm_cognitive_deployment" "chat" {
  name                 = "gpt-41-mini"
  cognitive_account_id = azurerm_cognitive_account.openai.id

  model {
    format  = "OpenAI"
    name    = "gpt-4.1-mini"
    version = "2025-04-14"
  }

  sku {
    name = "Standard"
  }
}


