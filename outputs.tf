# Outputs for AVM Compliant App Service Module

# =========================================
# App Service Outputs
# =========================================

output "app_service" {
  description = "Complete App Service resource object for module composition"
  value       = var.os_type == "Windows" ? azurerm_windows_web_app.app_service[0] : azurerm_linux_web_app.app_service[0]
  sensitive   = true
}

output "app_service_name" {
  description = "Name of the App Service"
  value       = local.app_service.name
}

output "app_service_id" {
  description = "ID of the App Service"
  value       = local.app_service.id
}

output "app_service_default_hostname" {
  description = "Default hostname of the App Service"
  value       = local.app_service.default_hostname
}

output "app_service_url" {
  description = "URL of the App Service"
  value       = "https://${local.app_service.default_hostname}"
}

output "app_service_principal_id" {
  description = "Principal ID of the App Service managed identity"
  value       = local.app_service.identity[0].principal_id
}

output "app_service_tenant_id" {
  description = "Tenant ID of the App Service managed identity"
  value       = local.app_service.identity[0].tenant_id
}

output "app_service_outbound_ip_addresses" {
  description = "Comma separated list of outbound IP addresses"
  value       = local.app_service.outbound_ip_addresses
}

output "app_service_possible_outbound_ip_addresses" {
  description = "Comma separated list of possible outbound IP addresses"
  value       = local.app_service.possible_outbound_ip_addresses
}

output "app_service_os_type" {
  description = "Operating system type of the App Service (Windows or Linux)"
  value       = var.os_type
}

# =========================================
# App Service Plan Outputs
# =========================================

output "app_service_plan" {
  description = "Complete App Service Plan resource object for module composition"
  value       = azurerm_service_plan.app_service_plan
}

output "app_service_plan_name" {
  description = "Name of the App Service Plan"
  value       = azurerm_service_plan.app_service_plan.name
}

output "app_service_plan_id" {
  description = "ID of the App Service Plan"
  value       = azurerm_service_plan.app_service_plan.id
}

output "app_service_plan_kind" {
  description = "Kind of App Service Plan"
  value       = azurerm_service_plan.app_service_plan.kind
}

# =========================================
# Application Insights Outputs
# =========================================

output "application_insights" {
  description = "Complete Application Insights resource object"
  value       = azurerm_application_insights.app_insights
  sensitive   = true
}

output "application_insights_name" {
  description = "Name of the Application Insights component"
  value       = azurerm_application_insights.app_insights.name
}

output "application_insights_id" {
  description = "ID of the Application Insights component"
  value       = azurerm_application_insights.app_insights.id
}

output "application_insights_app_id" {
  description = "App ID of the Application Insights component"
  value       = azurerm_application_insights.app_insights.app_id
}

output "application_insights_instrumentation_key" {
  description = "Instrumentation key for Application Insights"
  value       = azurerm_application_insights.app_insights.instrumentation_key
  sensitive   = true
}

output "application_insights_connection_string" {
  description = "Connection string for Application Insights"
  value       = azurerm_application_insights.app_insights.connection_string
  sensitive   = true
}

# =========================================
# Key Vault Outputs
# =========================================

output "key_vault" {
  description = "Complete Key Vault resource object for module composition"
  value       = azurerm_key_vault.app_kv
}

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = azurerm_key_vault.app_kv.name
}

output "key_vault_id" {
  description = "ID of the Key Vault"
  value       = azurerm_key_vault.app_kv.id
}

output "key_vault_uri" {
  description = "URI of the Key Vault"
  value       = azurerm_key_vault.app_kv.vault_uri
}

output "key_vault_resource_id" {
  description = "Azure Resource Manager ID of the Key Vault"
  value       = azurerm_key_vault.app_kv.id
}

# =========================================
# Private Endpoint Outputs
# =========================================

output "app_service_private_endpoint_id" {
  description = "ID of the App Service private endpoint"
  value       = var.enable_app_service_private_endpoint ? azurerm_private_endpoint.app_service_pe[0].id : null
}

output "app_service_private_endpoint_ip" {
  description = "Private IP address of the App Service private endpoint"
  value       = var.enable_app_service_private_endpoint ? azurerm_private_endpoint.app_service_pe[0].private_service_connection[0].private_ip_address : null
}

output "key_vault_private_endpoint_id" {
  description = "ID of the Key Vault private endpoint"
  value       = var.enable_key_vault_private_endpoint ? azurerm_private_endpoint.key_vault_pe[0].id : null
}

output "key_vault_private_endpoint_ip" {
  description = "Private IP address of the Key Vault private endpoint"
  value       = var.enable_key_vault_private_endpoint ? azurerm_private_endpoint.key_vault_pe[0].private_service_connection[0].private_ip_address : null
}

# =========================================
# Monitoring & Diagnostics Outputs
# =========================================

output "log_analytics_workspace" {
  description = "Complete Log Analytics Workspace resource object"
  value       = azurerm_log_analytics_workspace.app_workspace
  sensitive   = true
}

output "azure_portal_url" {
  description = "Direct link to the App Service in Azure Portal"
  value       = "https://portal.azure.com/#@/resource${local.app_service.id}"
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.app_workspace.name
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.app_workspace.id
}

output "diagnostic_storage_account_name" {
  description = "Name of the diagnostic storage account"
  value       = azurerm_storage_account.diag_storage.name
}
output "backup_storage_account_name" {
  description = "Name of the backup storage account"
  value       = var.enable_backup ? azurerm_storage_account.backup_storage[0].name : null
}

output "backup_storage_account_id" {
  description = "ID of the backup storage account"
  value       = var.enable_backup ? azurerm_storage_account.backup_storage[0].id : null
}

output "log_analytics_workspace_primary_shared_key" {
  description = "Primary shared key for the Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.app_workspace.primary_shared_key
  sensitive   = true
}

# =========================================
# Portal & Management Outputs
# =========================================

output "azure_portal_key_vault_url" {
  description = "Direct link to the Key Vault in Azure Portal"
  value       = "https://portal.azure.com/#@/resource${azurerm_key_vault.app_kv.id}"
}

output "resource_group_name" {
  description = "Name of the resource group"
  value       = data.azurerm_resource_group.m_devopschapter_rg.name
}

output "location" {
  description = "Azure region where resources are deployed"
  value       = data.azurerm_resource_group.m_devopschapter_rg.location
}

# =========================================
# Module Metadata (AVM Standard)
# =========================================

output "module_version" {
  description = "Version of this AVM module"
  value       = "1.0.0"
}

output "resource_ids" {
  description = "Map of all created resource IDs for easy reference"
  value = {
    app_service             = local.app_service.id
    app_service_plan        = azurerm_service_plan.app_service_plan.id
    key_vault               = azurerm_key_vault.app_kv.id
    application_insights    = azurerm_application_insights.app_insights.id
    log_analytics_workspace = azurerm_log_analytics_workspace.app_workspace.id
    diagnostic_storage      = azurerm_storage_account.diag_storage.id
    backup_storage          = var.enable_backup ? azurerm_storage_account.backup_storage[0].id : null
  }
}
output "diagnostic_storage_account_id" {
  description = "ID of the diagnostic storage account"
  value       = azurerm_storage_account.diag_storage.id
}