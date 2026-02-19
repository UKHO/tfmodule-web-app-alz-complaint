# Azure Verified Module (AVM) - App Service with Enhanced Security

## 📋 Overview

This Terraform module deploys an Azure App Service with comprehensive security, monitoring, and compliance features aligned with **Azure Verified Modules (AVM)** standards and **Azure Landing Zone (ALZ)** best practices.

### 🎯 Key Features

- ✅ **AVM-Compliant Architecture** - Follows Microsoft's verified module standards
- 🔒 **Enhanced Security** - Private endpoints, VNet integration, TLS 1.2+, RBAC
- 📊 **Comprehensive Monitoring** - Application Insights, Log Analytics, diagnostic settings
- 🔑 **Secrets Management** - Azure Key Vault with private endpoint support
- 💾 **Backup & Recovery** - Automated backup configuration
- 🏷️ **Consistent Naming** - Standardized resource naming convention
- 🌐 **Network Isolation** - Support for private endpoints and VNet integration
- 📈 **Zone Redundancy** - High availability with zone balancing (Premium SKUs)

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Azure Subscription                        │
│  ┌──────────────────────────────────────────────────────┐  │
│  │            Resource Group                             │  │
│  │  ┌──────────────────────────────────────────────┐   │  │
│  │  │  App Service Plan (P1v3)                     │   │  │
│  │  │  - Zone redundancy (optional)                │   │  │
│  │  └──────────────────────────────────────────────┘   │  │
│  │  ┌──────────────────────────────────────────────┐   │  │
│  │  │  App Service (Windows/Linux)                 │   │  │
│  │  │  - System-assigned managed identity          │   │  │
│  │  │  - VNet integration (outbound)               │   │  │
│  │  │  - Private endpoint (inbound)                │   │  │
│  │  │  - HTTPS only, TLS 1.2+                      │   │  │
│  │  │  - Health checks, Always On                  │   │  │
│  │  └──────────────────────────────────────────────┘   │  │
│  │  ┌──────────────────────────────────────────────┐   │  │
│  │  │  Key Vault                                   │   │  │
│  │  │  - Purge protection enabled                  │   │  │
│  │  │  - Soft delete (90 days)                     │   │  │
│  │  │  - Private endpoint support                  │   │  │
│  │  │  - Network ACLs configured                   │   │  │
│  │  └──────────────────────────────────────────────┘   │  │
│  │  ┌──────────────────────────────────────────────┐   │  │
│  │  │  Application Insights                        │   │  │
│  │  │  - Connected to Log Analytics                │   │  │
│  │  │  - Full telemetry collection                 │   │  │
│  │  └──────────────────────────────────────────────┘   │  │
│  │  ┌──────────────────────────────────────────────┐   │  │
│  │  │  Storage Accounts                            │   │  │
│  │  │  - Diagnostic logs storage                   │   │  │
│  │  │  - Backup storage (optional)                 │   │  │
│  │  └──────────────────────────────────────────────┘   │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## 🚀 Quick Start

### Prerequisites

- Terraform >= 1.3
- Azure CLI authenticated
- Azure subscription with appropriate permissions
- Virtual Network with subnets (for private endpoints and VNet integration)

### Basic Usage

```hcl
# Create terraform.tfvars file
subscription_id  = "your-subscription-id"
workload_name    = "webapp"
environment      = "prod"
region_shortname = "eus"
instance_number  = "001"

# Enable networking features
enable_public_network_access           = false
enable_app_service_private_endpoint    = true
enable_key_vault_private_endpoint      = true
vnet_integration_subnet_id             = "/subscriptions/.../subnets/app-subnet"
private_endpoint_subnet_id             = "/subscriptions/.../subnets/pe-subnet"

# Enable backup
enable_backup                = true
backup_frequency_unit        = "Day"
backup_frequency_interval    = 1
backup_retention_days        = 30
```

### Deployment Steps

```bash
# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Review planned changes
terraform plan

# Apply configuration
terraform apply

# View outputs
terraform output
```

## 📝 Resource Naming Convention

Resources follow AVM standard naming: `{resource_type}-{workload}-{environment}-{region}-{instance}`

Examples:
- App Service: `app-webapp-prod-eus-001`
- Key Vault: `kv-webapp-prodeus001`
- App Service Plan: `asp-webapp-prod-eus-001`
- Log Analytics: `log-webapp-prod-eus-001`

## 🔧 Configuration Options

### Security Features

| Feature | Variable | Default | Description |
|---------|----------|---------|-------------|
| HTTPS Only | (Always enabled) | `true` | Force HTTPS for all traffic |
| TLS Version | (Always configured) | `1.2` | Minimum TLS version |
| Client Certificates | `enable_client_certificate` | `false` | Mutual TLS authentication |
| Key Vault RBAC | `enable_key_vault_rbac` | `false` | Use RBAC instead of access policies |
| Public Access | `enable_public_network_access` | `false` | Allow public network access |

### Network Configuration

| Feature | Variable | Required When | Description |
|---------|----------|---------------|-------------|
| VNet Integration | `vnet_integration_subnet_id` | Outbound isolation | Subnet for app outbound traffic |
| Route All Traffic | `enable_vnet_route_all` | VNet integration | Route all traffic through VNet |
| App Private Endpoint | `enable_app_service_private_endpoint` | Inbound isolation | Private inbound access |
| KV Private Endpoint | `enable_key_vault_private_endpoint` | KV isolation | Private Key Vault access |
| IP Restrictions | `ip_restrictions` | IP filtering | List of allowed IPs |

### Backup Configuration

```hcl
enable_backup            = true
backup_frequency_unit    = "Day"    # Hour or Day
backup_frequency_interval = 1       # Every day
backup_retention_days    = 30       # Keep for 30 days
backup_start_time        = "2024-01-01T02:00:00Z"
```

### High Availability

```hcl
enable_zone_redundancy = true  # Requires Premium SKU (P1v3+)
sku_name              = "P1v3"
enable_always_on      = true
health_check_path     = "/health"
```

## 📤 Outputs

### Essential Outputs

```hcl
output "app_service_url"              # https://app-webapp-prod-eus-001.azurewebsites.net
output "app_service_principal_id"     # Managed identity for RBAC
output "key_vault_uri"                # https://kv-webapp-prodeus001.vault.azure.net/
output "application_insights_key"     # For application instrumentation
```

### Module Composition

```hcl
output "resource_ids"                 # Map of all resource IDs
output "app_service"                  # Complete App Service object
output "key_vault"                    # Complete Key Vault object
```

[View complete outputs documentation](outputs.tf)

## 🔐 Security Compliance

### AVM Security Requirements ✅

- [x] HTTPS enforcement
- [x] Minimum TLS 1.2
- [x] FTP disabled (FTPS only)
- [x] System-assigned managed identity
- [x] Key Vault integration
- [x] Network isolation options
- [x] Diagnostic logging enabled
- [x] Soft delete & purge protection

### ALZ Compliance ✅

- [x] Tag governance
- [x] Naming conventions
- [x] Monitoring integration
- [x] Backup configuration
- [x] RBAC support
- [x] Private networking

## 📊 Monitoring & Diagnostics

### Included Monitoring

- **Application Insights**: Full APM with auto-instrumentation
- **Log Analytics**: Centralized log aggregation
- **Diagnostic Settings**: HTTP logs, console logs, app logs
- **Metrics**: CPU, memory, requests, response time

### Accessing Logs

```bash
# View Application Insights in portal
terraform output azure_portal_url

# Query logs using Azure CLI
az monitor app-insights query \
  --app $(terraform output -raw application_insights_name) \
  --analytics-query "requests | take 100"
```

## 🎛️ Advanced Configuration

### IP Restrictions Example

```hcl
ip_restrictions = [
  {
    name       = "Corporate Network"
    ip_address = "203.0.113.0/24"
    priority   = 100
    action     = "Allow"
  },
  {
    name       = "VPN Gateway"
    ip_address = "198.51.100.50/32"
    priority   = 110
    action     = "Allow"
  }
]
```

### Custom Tags

```hcl
common_tags = {
  Environment    = "Production"
  Project        = "Customer Portal"
  Owner          = "Platform Team"
  CostCenter     = "Engineering"
  Compliance     = "AVM"
  DataClass      = "Internal"
  BusinessUnit   = "Digital"
}
```

### RBAC Configuration

```hcl
enable_rbac_assignments = true
rbac_principal_id       = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"  # AAD user/group/SP
enable_key_vault_rbac   = true
```

## 🔄 Upgrade & Migration

### From Standard to AVM Module

1. **Backup current state**: `terraform state pull > backup.tfstate`
2. **Update variables**: Use new naming convention variables
3. **Plan carefully**: Review all changes with `terraform plan`
4. **Apply incrementally**: Consider using `-target` for sensitive resources

### Breaking Changes from v0.x

- Naming convention changed to use `workload_name`, `environment`, `region_shortname`
- `enable_private_endpoint` split into `enable_app_service_private_endpoint` and `enable_key_vault_private_endpoint`
- Storage account names now use consistent naming (requires recreation)

## 🧪 Testing

```bash
# Validate Terraform syntax
terraform validate

# Check formatting
terraform fmt -check

# Security scanning with tfsec
tfsec .

# Cost estimation
terraform plan | grep -A 5 "azurerm_"
```

## 📚 Additional Resources

- [Azure Verified Modules](https://aka.ms/avm)
- [Azure Landing Zone Architecture](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/)
- [App Service Best Practices](https://learn.microsoft.com/azure/app-service/app-service-best-practices)
- [Terraform AzureRM Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)

## 🤝 Contributing

This module follows AVM standards. When contributing:

1. Follow the naming convention
2. Add appropriate validation blocks
3. Update documentation
4. Include examples
5. Test thoroughly

## 📄 License

This module is provided as-is under standard Terraform licensing.

## 🆘 Support

For issues or questions:

1. Check the [troubleshooting guide](#troubleshooting)
2. Review Azure service health
3. Check Terraform state consistency
4. Contact your Azure support team

## 🔍 Troubleshooting

### Common Issues

**Key Vault name already exists**
- Key Vault names must be globally unique
- Solution: Change `workload_name` or `instance_number`

**Private endpoint subnet issues**
- Ensure subnet has `private_endpoint_network_policies` disabled
- Solution: Configure subnet properly before deployment

**Backup fails to start**
- Requires storage account with appropriate permissions
- Solution: Check SAS token expiry and permissions

### Diagnostic Commands

```bash
# Check resource state
terraform state list

# View specific resource
terraform state show azurerm_windows_web_app.app_service

# Refresh state
terraform refresh

# View detailed plan
terraform plan -out=plan.tfplan
terraform show plan.tfplan
```

---

**Module Version**: 1.0.0  
**Last Updated**: January 2026  
**Compliance**: AVM + ALZ  
**Terraform**: >= 1.3  
**Provider**: azurerm >= 4.8.0
