# =========================================
# AVM Compliant App Service Module Variables
# =========================================

# =========================================
# Required Variables
# =========================================

variable "subscription_id" {
  description = "The Azure subscription ID to deploy resources to"
  type        = string
  default     = "0eaeb992-8461-4308-ab7c-81d9f9b29356" # Cloud Discovery Alpha - 19732
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
  default     = "m-devopschapter-rg"
}

variable "location" {
  description = "The Azure region where resources will be deployed"
  type        = string
  default     = "East US"
}

# =========================================
# Naming Convention Variables (AVM Standard)
# =========================================

variable "workload_name" {
  description = "Name of the workload for resource naming convention"
  type        = string
  default     = "webapp"

  validation {
    condition     = can(regex("^[a-z0-9]{2,10}$", var.workload_name))
    error_message = "Workload name must be 2-10 characters, lowercase alphanumeric only."
  }
}

variable "environment" {
  description = "Environment name (dev, test, prod) for resource naming"
  type        = string
  default     = "prod"

  validation {
    condition     = contains(["dev", "test", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, test, staging, or prod."
  }
}

variable "region_shortname" {
  description = "Short name for the Azure region (e.g., eus for East US, wus for West US)"
  type        = string
  default     = "eus"

  validation {
    condition     = can(regex("^[a-z]{2,4}$", var.region_shortname))
    error_message = "Region shortname must be 2-4 lowercase letters."
  }
}

variable "instance_number" {
  description = "Instance number for multiple deployments in the same environment"
  type        = string
  default     = "001"

  validation {
    condition     = can(regex("^[0-9]{3}$", var.instance_number))
    error_message = "Instance number must be exactly 3 digits."
  }
}

# =========================================
# App Service Plan Variables
# =========================================

variable "os_type" {
  description = "The operating system type for the App Service Plan"
  type        = string
  default     = "Windows"

  validation {
    condition     = contains(["Windows", "Linux"], var.os_type)
    error_message = "OS type must be either 'Windows' or 'Linux'."
  }
}

variable "sku_name" {
  description = "The SKU name for the App Service Plan"
  type        = string
  default     = "P1v3"

  validation {
    condition = contains([
      "B1", "B2", "B3",
      "S1", "S2", "S3",
      "P1v2", "P2v2", "P3v2",
      "P1v3", "P2v3", "P3v3",
      "I1v2", "I2v2", "I3v2"
    ], var.sku_name)
    error_message = "SKU name must be a valid App Service Plan SKU."
  }
}

variable "enable_zone_redundancy" {
  description = "Enable zone redundancy for the App Service Plan (Premium SKUs only)"
  type        = bool
  default     = false
}

# =========================================
# App Service Variables
# =========================================

variable "node_version" {
  description = "Node.js version for the application stack. Use ~18 for Windows, 18-lts for Linux"
  type        = string
  default     = "~18"
  
  validation {
    condition = (
      var.os_type == "Windows" ? can(regex("^~[0-9]+$", var.node_version)) : can(regex("^[0-9]+-lts$", var.node_version))
    )
    error_message = "Node version must match format: Windows: ~18, Linux: 18-lts"
  }
}

variable "enable_always_on" {
  description = "Enable Always On feature for the App Service"
  type        = bool
  default     = true
}

variable "enable_client_certificate" {
  description = "Enable client certificate authentication"
  type        = bool
  default     = false
}

variable "health_check_path" {
  description = "Path for health check endpoint"
  type        = string
  default     = null
}

variable "health_check_eviction_time" {
  description = "Time in minutes after which app will be restarted if unhealthy"
  type        = number
  default     = 10

  validation {
    condition     = var.health_check_eviction_time >= 2 && var.health_check_eviction_time <= 10
    error_message = "Health check eviction time must be between 2 and 10 minutes."
  }
}

# =========================================
# Network Variables (AVM Standard)
# =========================================

variable "enable_public_network_access" {
  description = "Enable public network access to resources (set to false for private-only access)"
  type        = bool
  default     = false
}

variable "vnet_integration_subnet_id" {
  description = "Subnet ID for VNet integration (outbound traffic)"
  type        = string
  default     = null
}

variable "enable_vnet_route_all" {
  description = "Route all outbound traffic through VNet integration"
  type        = bool
  default     = false
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for private endpoints (inbound traffic)"
  type        = string
  default     = null
}

variable "enable_app_service_private_endpoint" {
  description = "Enable private endpoint for the App Service"
  type        = bool
  default     = false
}

variable "app_service_private_dns_zone_ids" {
  description = "List of Private DNS Zone IDs for App Service private endpoint"
  type        = list(string)
  default     = []
}

variable "enable_key_vault_private_endpoint" {
  description = "Enable private endpoint for the Key Vault"
  type        = bool
  default     = false
}

variable "key_vault_private_dns_zone_ids" {
  description = "List of Private DNS Zone IDs for Key Vault private endpoint"
  type        = list(string)
  default     = []
}

variable "ip_restrictions" {
  description = "List of IP restrictions for the App Service"
  type = list(object({
    name       = string
    ip_address = string
    priority   = number
    action     = string
  }))
  default = []
}

# =========================================
# Security Variables (AVM Standard)
# =========================================

variable "key_vault_sku" {
  description = "SKU for the Key Vault"
  type        = string
  default     = "standard"

  validation {
    condition     = contains(["standard", "premium"], var.key_vault_sku)
    error_message = "Key Vault SKU must be either 'standard' or 'premium'."
  }
}

variable "enable_key_vault_rbac" {
  description = "Use Azure RBAC for Key Vault authorization instead of access policies"
  type        = bool
  default     = false
}

variable "key_vault_allowed_ips" {
  description = "List of allowed IP addresses for Key Vault network ACLs"
  type        = list(string)
  default     = []
}

# =========================================
# Monitoring & Diagnostics Variables
# =========================================

variable "log_retention_days" {
  description = "Number of days to retain application logs"
  type        = number
  default     = 30

  validation {
    condition     = var.log_retention_days >= 1 && var.log_retention_days <= 365
    error_message = "Log retention days must be between 1 and 365."
  }
}

variable "diagnostic_storage_replication" {
  description = "Replication type for diagnostic storage account"
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS"], var.diagnostic_storage_replication)
    error_message = "Storage replication type must be LRS, GRS, RAGRS, or ZRS."
  }
}

# =========================================
# Backup Variables (AVM Standard)
# =========================================

variable "enable_backup" {
  description = "Enable backup for the App Service"
  type        = bool
  default     = false
}

variable "backup_storage_replication" {
  description = "Replication type for backup storage account"
  type        = string
  default     = "GRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS"], var.backup_storage_replication)
    error_message = "Storage replication type must be LRS, GRS, RAGRS, or ZRS."
  }
}

variable "backup_frequency_interval" {
  description = "Backup frequency interval (number of hours or days)"
  type        = number
  default     = 1
}

variable "backup_frequency_unit" {
  description = "Backup frequency unit (Hour or Day)"
  type        = string
  default     = "Day"

  validation {
    condition     = contains(["Hour", "Day"], var.backup_frequency_unit)
    error_message = "Backup frequency unit must be either 'Hour' or 'Day'."
  }
}

variable "backup_retention_days" {
  description = "Number of days to retain backups"
  type        = number
  default     = 30

  validation {
    condition     = var.backup_retention_days >= 1 && var.backup_retention_days <= 30
    error_message = "Backup retention days must be between 1 and 30."
  }
}

variable "backup_start_time" {
  description = "Start time for backups (ISO 8601 format, e.g., 2024-01-01T02:00:00Z)"
  type        = string
  default     = null
}

# =========================================
# RBAC Variables (AVM Standard)
# =========================================

variable "enable_rbac_assignments" {
  description = "Enable RBAC role assignments for the resources"
  type        = bool
  default     = false
}

variable "rbac_principal_id" {
  description = "Principal ID (user, group, or service principal) for RBAC assignments"
  type        = string
  default     = null
}

# =========================================
# Tags Variables (AVM Standard)
# =========================================

variable "common_tags" {
  description = "Common tags to be applied to all resources"
  type        = map(string)
  default = {
    "Environment" = "Production"
    "Project"     = "WebApp"
    "Owner"       = "DevOps Team"
    "CostCenter"  = "IT"
    "Compliance"  = "AVM"
  }
}
