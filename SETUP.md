# Terraform State and Subscription Setup

## Quick Setup Commands

### 1. Set Azure Subscription
Choose your target subscription and run:
```powershell
# List available subscriptions
az account list --output table

# Set your target subscription (replace with your subscription name/ID)
az account set --subscription "Visual Studio Enterprise Subscription"

# Verify the current subscription
az account show --output table
```

### 2. Configure Terraform State Backend (Choose One Option)

#### Option A: Local State (Development/Testing)
- **Default behavior** - state stored locally in `terraform.tfstate`
- **Pros**: Simple, no additional setup required
- **Cons**: Not suitable for teams, no state locking, risk of state loss

```powershell
# No additional configuration needed
terraform init
```

#### Option B: Azure Storage Backend (Recommended for Production)

**Step 1: Create Storage Account for State**
```powershell
# Set variables
$RESOURCE_GROUP_NAME = "rg-terraform-state"
$STORAGE_ACCOUNT_NAME = "stterraformstate$(Get-Random -Minimum 100 -Maximum 999)"
$CONTAINER_NAME = "tfstate"
$LOCATION = "East US"

# Create resource group
az group create --name $RESOURCE_GROUP_NAME --location $LOCATION

# Create storage account
az storage account create `
    --resource-group $RESOURCE_GROUP_NAME `
    --name $STORAGE_ACCOUNT_NAME `
    --sku Standard_LRS `
    --encryption-services blob

# Create blob container
az storage container create `
    --name $CONTAINER_NAME `
    --account-name $STORAGE_ACCOUNT_NAME
```

**Step 2: Update Backend Configuration**
Edit `main.tf` and uncomment/update the backend block:
```hcl
backend "azurerm" {
  resource_group_name  = "rg-terraform-state"
  storage_account_name = "stterraformstate123"  # Use your actual storage account name
  container_name       = "tfstate"
  key                  = "app-service.terraform.tfstate"
}
```

**Step 3: Initialize with Backend**
```powershell
terraform init
```

#### Option C: Terraform Cloud Backend
1. Create account at [Terraform Cloud](https://app.terraform.io)
2. Create organization and workspace
3. Update backend configuration:
```hcl
backend "remote" {
  organization = "your-organization"
  
  workspaces {
    name = "app-service-prod"
  }
}
```

## Subscription Configuration Methods

### Method 1: Azure CLI (Recommended)
```powershell
az login
az account set --subscription "your-subscription-name-or-id"
```

### Method 2: Environment Variables
```powershell
$env:ARM_SUBSCRIPTION_ID = "8ee1ec98-0c87-4180-8487-a3c12bb5a13d"
$env:ARM_CLIENT_ID = "your-service-principal-client-id"
$env:ARM_CLIENT_SECRET = "your-service-principal-secret"
$env:ARM_TENANT_ID = "9134ca48-663d-4a05-968a-31a42f0aed3e"
```

### Method 3: Terraform Variables
Update `terraform.tfvars`:
```hcl
subscription_id = "8ee1ec98-0c87-4180-8487-a3c12bb5a13d"
```

Then uncomment the subscription_id line in the provider block in `main.tf`:
```hcl
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
```

## Complete Setup Workflow

### For Development Environment
```powershell
# 1. Set subscription
az account set --subscription "Visual Studio Enterprise Subscription"

# 2. Copy and customize variables
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# 3. Initialize and deploy
terraform init
terraform validate
terraform plan
terraform apply
```

### For Production Environment
```powershell
# 1. Create state storage
$RESOURCE_GROUP_NAME = "rg-terraform-state"
$STORAGE_ACCOUNT_NAME = "stterraformstateprod001"
az group create --name $RESOURCE_GROUP_NAME --location "East US"
az storage account create --resource-group $RESOURCE_GROUP_NAME --name $STORAGE_ACCOUNT_NAME --sku Standard_LRS
az storage container create --name tfstate --account-name $STORAGE_ACCOUNT_NAME

# 2. Update main.tf backend configuration
# 3. Set subscription
az account set --subscription "your-production-subscription"

# 4. Initialize with backend
terraform init

# 5. Deploy
terraform plan
terraform apply
```

## State Management Best Practices

### Security
- Use managed identity or service principal for authentication
- Enable storage account firewall rules
- Use private endpoints for storage account
- Enable audit logging

### Organization
- Use separate state files for different environments
- Use descriptive state file keys: `{environment}/{component}.terraform.tfstate`
- Implement state locking with Azure Storage

### Backup
- Enable versioning on storage account
- Regular state backups
- Test state recovery procedures

## Troubleshooting

### Common Issues

1. **Authentication Errors**
   ```powershell
   az login --scope https://management.core.windows.net//.default
   ```

2. **Backend Configuration Errors**
   ```powershell
   terraform init -reconfigure
   ```

3. **State Lock Issues**
   ```powershell
   terraform force-unlock <lock-id>
   ```

4. **Subscription Permission Issues**
   - Verify you have `Contributor` role or higher
   - Check subscription is enabled and active

### Verification Commands
```powershell
# Check current subscription
az account show

# List available locations
az account list-locations --output table

# Test Terraform configuration
terraform validate
terraform plan -var-file="terraform.tfvars"
```