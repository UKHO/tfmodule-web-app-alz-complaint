# Windows App Service Configuration
subscription_id  = "0eaeb992-8461-4308-ab7c-81d9f9b29356"

# Naming Convention
workload_name    = "webapp"
environment      = "prod"
region_shortname = "eus"
instance_number  = "001"

# App Service Configuration
os_type      = "Windows"
sku_name     = "P1v3"
node_version = "~18"

# Basic Settings
enable_always_on       = true
enable_zone_redundancy = false

# Network Configuration
enable_public_network_access        = false
enable_app_service_private_endpoint = false
enable_key_vault_private_endpoint   = false

# Security
key_vault_sku             = "standard"
enable_key_vault_rbac     = false
enable_client_certificate = false

# Monitoring
log_retention_days = 30

# Backup
enable_backup             = false
backup_frequency_unit     = "Day"
backup_frequency_interval = 1
backup_retention_days     = 30

# Tags
common_tags = {
  Environment  = "Production"
  Project      = "WebApp"
  Owner        = "DevOps Team"
  CostCenter   = "IT"
  Compliance   = "AVM"
  OS           = "Windows"
}
