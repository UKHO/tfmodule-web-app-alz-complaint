# ALZ Compliant Azure App Service Deployment using Azure Verified Modules
terraform {
  required_version = ">= 1.3"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.8.0, < 5.0.0"
    }
  }

  # Backend configuration for remote state storage
  # Uncomment and configure for production use
  # backend "azurerm" {
  #   resource_group_name  = "rg-terraform-state" 
  #   storage_account_name = "stterraformstate001"
  #   container_name       = "tfstate"
  #   key                  = "app-service.terraform.tfstate"
  # }
}

provider "azurerm" {
  features {}

  # Explicitly set subscription ID for Cloud Discovery Alpha
  subscription_id = var.subscription_id
}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

# Locals for consistent naming convention (AVM standard)
locals {
  # Naming convention: {resource_type}-{workload}-{environment}-{region}-{instance}
  naming_suffix = "${var.environment}-${var.region_shortname}-${var.instance_number}"

  resource_names = {
    app_service_plan     = "asp-${var.workload_name}-${local.naming_suffix}"
    app_service          = "app-${var.workload_name}-${local.naming_suffix}"
    key_vault            = "kv-${var.workload_name}-${var.environment}${var.region_shortname}${var.instance_number}"
    app_insights         = "appi-${var.workload_name}-${local.naming_suffix}"
    log_analytics        = "log-${var.workload_name}-${local.naming_suffix}"
    storage_account      = "st${var.workload_name}${var.environment}${random_string.storage_suffix.result}"
    private_endpoint_app = "pep-${var.workload_name}-app-${local.naming_suffix}"
    private_endpoint_kv  = "pep-${var.workload_name}-kv-${local.naming_suffix}"
    backup_container     = "backup-${var.workload_name}-${local.naming_suffix}"
  }

  # Merged tags following AVM standards
  tags = merge(
    var.common_tags,
    {
      "ManagedBy"     = "Terraform"
      "Module"        = "AVM-AppService"
      "ModuleVersion" = "1.0.0"
      "LastUpdated"   = timestamp()
    }
  )
  
  # Helper to get the active app service resource
  app_service = var.os_type == "Windows" ? azurerm_windows_web_app.app_service[0] : azurerm_linux_web_app.app_service[0]
}

# Resource Group
data "azurerm_resource_group" "m_devopschapter_rg" {
  name = "m-devopschapter-rg"
}


# App Service Plan
resource "azurerm_service_plan" "app_service_plan" {
  name                = local.resource_names.app_service_plan
  resource_group_name = data.azurerm_resource_group.m_devopschapter_rg.name
  location            = data.azurerm_resource_group.m_devopschapter_rg.location
  os_type             = var.os_type
  sku_name            = var.sku_name

  # AVM: Zone redundancy for production workloads
  zone_balancing_enabled = var.enable_zone_redundancy

  tags = local.tags
}

# Log Analytics Workspace for Application Insights and diagnostic logs
resource "azurerm_log_analytics_workspace" "app_workspace" {
  name                = local.resource_names.log_analytics
  location            = data.azurerm_resource_group.m_devopschapter_rg.location
  resource_group_name = data.azurerm_resource_group.m_devopschapter_rg.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days

  # AVM: Additional security settings
  internet_ingestion_enabled = var.enable_public_network_access
  internet_query_enabled     = var.enable_public_network_access

  tags = local.tags
}

# Application Insights
resource "azurerm_application_insights" "app_insights" {
  name                = local.resource_names.app_insights
  location            = data.azurerm_resource_group.m_devopschapter_rg.location
  resource_group_name = data.azurerm_resource_group.m_devopschapter_rg.name
  application_type    = "web"
  workspace_id        = azurerm_log_analytics_workspace.app_workspace.id

  # AVM: Disable public network access for enhanced security
  internet_ingestion_enabled = var.enable_public_network_access
  internet_query_enabled     = var.enable_public_network_access

  tags = local.tags
}

# Key Vault for storing secrets (ALZ recommended)
resource "azurerm_key_vault" "app_kv" {
  name                = local.resource_names.key_vault
  location            = data.azurerm_resource_group.m_devopschapter_rg.location
  resource_group_name = data.azurerm_resource_group.m_devopschapter_rg.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = var.key_vault_sku

  # AVM Security requirements
  purge_protection_enabled      = true
  soft_delete_retention_days    = 90
  public_network_access_enabled = var.enable_public_network_access
  rbac_authorization_enabled    = var.enable_key_vault_rbac

  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = var.key_vault_allowed_ips
  }

  tags = local.tags
}

# Private Endpoint for Key Vault (AVM recommended)
resource "azurerm_private_endpoint" "key_vault_pe" {
  count               = var.enable_key_vault_private_endpoint ? 1 : 0
  name                = local.resource_names.private_endpoint_kv
  location            = data.azurerm_resource_group.m_devopschapter_rg.location
  resource_group_name = data.azurerm_resource_group.m_devopschapter_rg.name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${local.resource_names.private_endpoint_kv}-psc"
    private_connection_resource_id = azurerm_key_vault.app_kv.id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = var.key_vault_private_dns_zone_ids
  }

  tags = local.tags
}

# Key Vault Access Policy for App Service
resource "azurerm_key_vault_access_policy" "app_service_policy" {
  key_vault_id = azurerm_key_vault.app_kv.id
  tenant_id    = data.azurerm_client_config.current.tenant_id
  object_id    = local.app_service.identity[0].principal_id

  secret_permissions = [
    "Get",
    "List"
  ]
}

# Windows App Service with AVM compliance features
resource "azurerm_windows_web_app" "app_service" {
  count               = var.os_type == "Windows" ? 1 : 0
  name                = local.resource_names.app_service
  resource_group_name = data.azurerm_resource_group.m_devopschapter_rg.name
  location            = data.azurerm_resource_group.m_devopschapter_rg.location
  service_plan_id     = azurerm_service_plan.app_service_plan.id

  # AVM Security requirements
  https_only                    = true
  client_certificate_enabled    = var.enable_client_certificate
  client_certificate_mode       = var.enable_client_certificate ? "Required" : "Optional"
  public_network_access_enabled = var.enable_public_network_access

  # Virtual Network Integration (AVM recommended)
  virtual_network_subnet_id = var.vnet_integration_subnet_id

  # Managed Identity (AVM recommended)
  identity {
    type = "SystemAssigned"
  }

  site_config {
    # AVM Security requirements
    always_on                         = var.enable_always_on
    ftps_state                        = "FtpsOnly"
    http2_enabled                     = true
    minimum_tls_version               = "1.2"
    scm_minimum_tls_version           = "1.2"
    use_32_bit_worker                 = false
    vnet_route_all_enabled            = var.enable_vnet_route_all
    remote_debugging_enabled          = false
    health_check_path                 = var.health_check_path
    health_check_eviction_time_in_min = var.health_check_path != null ? var.health_check_eviction_time : null

    # AVM: IP restrictions for additional security
    dynamic "ip_restriction" {
      for_each = var.ip_restrictions
      content {
        name       = ip_restriction.value.name
        ip_address = ip_restriction.value.ip_address
        priority   = ip_restriction.value.priority
        action     = ip_restriction.value.action
      }
    }

    application_stack {
      current_stack = "node"
      node_version  = var.node_version
    }
  }

  app_settings = {
    "APPINSIGHTS_INSTRUMENTATIONKEY"        = azurerm_application_insights.app_insights.instrumentation_key
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.app_insights.connection_string
    "WEBSITE_RUN_FROM_PACKAGE"              = "1"

    # Key Vault reference for secrets
    "ConnectionString" = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.app_kv.name};SecretName=ConnectionString)"
  }

  # ALZ compliance logging
  logs {
    detailed_error_messages = true
    failed_request_tracing  = true

    http_logs {
      file_system {
        retention_in_days = var.log_retention_days
        retention_in_mb   = 35
      }
    }

    application_logs {
      file_system_level = "Information"
    }
  }

  tags = local.tags

  # AVM: Backup configuration
  dynamic "backup" {
    for_each = var.enable_backup ? [1] : []
    content {
      name                = local.resource_names.backup_container
      storage_account_url = "${azurerm_storage_account.backup_storage[0].primary_blob_endpoint}${azurerm_storage_container.backup_container[0].name}${data.azurerm_storage_account_blob_container_sas.backup_sas[0].sas}"
      enabled             = true

      schedule {
        frequency_interval       = var.backup_frequency_interval
        frequency_unit           = var.backup_frequency_unit
        retention_period_days    = var.backup_retention_days
        keep_at_least_one_backup = true
        start_time               = var.backup_start_time
      }
    }
  }
}

# Linux App Service with AVM compliance features
resource "azurerm_linux_web_app" "app_service" {
  count               = var.os_type == "Linux" ? 1 : 0
  name                = local.resource_names.app_service
  resource_group_name = data.azurerm_resource_group.m_devopschapter_rg.name
  location            = data.azurerm_resource_group.m_devopschapter_rg.location
  service_plan_id     = azurerm_service_plan.app_service_plan.id

  # AVM Security requirements
  https_only                    = true
  client_certificate_enabled    = var.enable_client_certificate
  client_certificate_mode       = var.enable_client_certificate ? "Required" : "Optional"
  public_network_access_enabled = var.enable_public_network_access

  # Virtual Network Integration (AVM recommended)
  virtual_network_subnet_id = var.vnet_integration_subnet_id

  # Managed Identity (AVM recommended)
  identity {
    type = "SystemAssigned"
  }

  site_config {
    # AVM Security requirements
    always_on                         = var.enable_always_on
    ftps_state                        = "FtpsOnly"
    http2_enabled                     = true
    minimum_tls_version               = "1.2"
    scm_minimum_tls_version           = "1.2"
    vnet_route_all_enabled            = var.enable_vnet_route_all
    remote_debugging_enabled          = false
    health_check_path                 = var.health_check_path
    health_check_eviction_time_in_min = var.health_check_path != null ? var.health_check_eviction_time : null

    # AVM: IP restrictions for additional security
    dynamic "ip_restriction" {
      for_each = var.ip_restrictions
      content {
        name       = ip_restriction.value.name
        ip_address = ip_restriction.value.ip_address
        priority   = ip_restriction.value.priority
        action     = ip_restriction.value.action
      }
    }

    application_stack {
      node_version = var.node_version
    }
  }

  app_settings = {
    "APPINSIGHTS_INSTRUMENTATIONKEY"        = azurerm_application_insights.app_insights.instrumentation_key
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.app_insights.connection_string
    "WEBSITE_RUN_FROM_PACKAGE"              = "1"

    # Key Vault reference for secrets
    "ConnectionString" = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.app_kv.name};SecretName=ConnectionString)"
  }

  # ALZ compliance logging
  logs {
    detailed_error_messages = true
    failed_request_tracing  = true

    http_logs {
      file_system {
        retention_in_days = var.log_retention_days
        retention_in_mb   = 35
      }
    }

    application_logs {
      file_system_level = "Information"
    }
  }

  tags = local.tags

  # AVM: Backup configuration
  dynamic "backup" {
    for_each = var.enable_backup ? [1] : []
    content {
      name                = local.resource_names.backup_container
      storage_account_url = "${azurerm_storage_account.backup_storage[0].primary_blob_endpoint}${azurerm_storage_container.backup_container[0].name}${data.azurerm_storage_account_blob_container_sas.backup_sas[0].sas}"
      enabled             = true

      schedule {
        frequency_interval       = var.backup_frequency_interval
        frequency_unit           = var.backup_frequency_unit
        retention_period_days    = var.backup_retention_days
        keep_at_least_one_backup = true
        start_time               = var.backup_start_time
      }
    }
  }
}

# Storage Account for backups
resource "azurerm_storage_account" "backup_storage" {
  count                    = var.enable_backup ? 1 : 0
  name                     = "stbkp${var.workload_name}${var.environment}${random_string.storage_suffix.result}"
  resource_group_name      = data.azurerm_resource_group.m_devopschapter_rg.name
  location                 = data.azurerm_resource_group.m_devopschapter_rg.location
  account_tier             = "Standard"
  account_replication_type = var.backup_storage_replication

  # AVM: Enhanced security
  min_tls_version               = "TLS1_2"
  https_traffic_only_enabled    = true
  public_network_access_enabled = false

  tags = local.tags
}

resource "azurerm_storage_container" "backup_container" {
  count                 = var.enable_backup ? 1 : 0
  name                  = "backups"
  storage_account_name  = azurerm_storage_account.backup_storage[0].name
  container_access_type = "private"
}

data "azurerm_storage_account_blob_container_sas" "backup_sas" {
  count             = var.enable_backup ? 1 : 0
  connection_string = azurerm_storage_account.backup_storage[0].primary_connection_string
  container_name    = azurerm_storage_container.backup_container[0].name
  https_only        = true

  start  = timestamp()
  expiry = timeadd(timestamp(), "8760h") # 1 year

  permissions {
    read   = true
    write  = true
    delete = true
    list   = true
    add    = true
    create = true
  }
}

# Private Endpoint for App Service (AVM recommended for enhanced security)
resource "azurerm_private_endpoint" "app_service_pe" {
  count               = var.enable_app_service_private_endpoint ? 1 : 0
  name                = local.resource_names.private_endpoint_app
  location            = data.azurerm_resource_group.m_devopschapter_rg.location
  resource_group_name = data.azurerm_resource_group.m_devopschapter_rg.name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${local.resource_names.private_endpoint_app}-psc"
    private_connection_resource_id = local.app_service.id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = var.app_service_private_dns_zone_ids
  }

  tags = local.tags
}

# Storage Account for diagnostic logs
resource "azurerm_storage_account" "diag_storage" {
  name                     = local.resource_names.storage_account
  resource_group_name      = data.azurerm_resource_group.m_devopschapter_rg.name
  location                 = data.azurerm_resource_group.m_devopschapter_rg.location
  account_tier             = "Standard"
  account_replication_type = var.diagnostic_storage_replication

  # AVM: Enhanced security settings
  min_tls_version               = "TLS1_2"
  https_traffic_only_enabled    = true
  public_network_access_enabled = var.enable_public_network_access

  # AVM: Advanced threat protection
  blob_properties {
    delete_retention_policy {
      days = var.log_retention_days
    }
    container_delete_retention_policy {
      days = var.log_retention_days
    }
  }

  tags = local.tags
}

# Random string for storage account naming
resource "random_string" "storage_suffix" {
  length  = 8
  special = false
  upper   = false
}

# Diagnostic Settings for AVM compliance monitoring
resource "azurerm_monitor_diagnostic_setting" "app_service_diag" {
  name               = "${local.resource_names.app_service}-diag"
  target_resource_id = local.app_service.id

  # Use the created Log Analytics workspace
  log_analytics_workspace_id = azurerm_log_analytics_workspace.app_workspace.id

  enabled_log {
    category = "AppServiceHTTPLogs"
  }

  enabled_log {
    category = "AppServiceConsoleLogs"
  }

  enabled_log {
    category = "AppServiceAppLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# RBAC Role Assignments (AVM recommended)
resource "azurerm_role_assignment" "app_service_contributor" {
  count                = var.enable_rbac_assignments ? 1 : 0
  scope                = local.app_service.id
  role_definition_name = "Website Contributor"
  principal_id         = var.rbac_principal_id
}

resource "azurerm_role_assignment" "key_vault_secrets_user" {
  count                = var.enable_rbac_assignments && var.enable_key_vault_rbac ? 1 : 0
  scope                = azurerm_key_vault.app_kv.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = local.app_service.identity[0].principal_id
}