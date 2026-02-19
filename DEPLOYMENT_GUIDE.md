# Dual OS Deployment Guide

This guide shows how to deploy both Windows and Linux App Services using separate tfvars files.

## 📋 Prerequisites

- Terraform initialized: `terraform init`
- Azure CLI authenticated
- Appropriate Azure permissions

## 🚀 Deployment Commands

### Option A: Deploy Both (Recommended - Using Separate State Files)

**Step 1: Deploy Windows App Service**
```bash
# Plan
terraform plan -var-file="windows.tfvars" -out=windows.tfplan

# Review the plan, then apply with state file
terraform apply -state="terraform-windows.tfstate" windows.tfplan

# View outputs
terraform output -state="terraform-windows.tfstate"
```

**Step 2: Deploy Linux App Service**
```bash
# Plan
terraform plan -var-file="linux.tfvars" -out=linux.tfplan

# Review the plan, then apply with state file
terraform apply -state="terraform-linux.tfstate" linux.tfplan

# View outputs
terraform output -state="terraform-linux.tfstate"
```

**⚠️ Important**: This approach will use the default `terraform.tfstate` for planning, then save to separate state files on apply.

### Option B: Single State File (Switching Between Them)

⚠️ **Warning**: This approach will recreate resources when you switch between them!

```bash
# Deploy Windows
terraform plan -var-file="windows.tfvars" -out=windows.tfplan
terraform apply windows.tfplan

# To switch to Linux (will DESTROY Windows resources!)
terraform plan -var-file="linux.tfvars" -out=linux.tfplan
terraform apply linux.tfplan
```

## 📊 Verify Deployments

### Check Windows Deployment
```bash
terraform output -state="terraform-windows.tfstate" app_service_url
terraform output -state="terraform-windows.tfstate" azure_portal_url
```

### Check Linux Deployment
```bash
terraform output -state="terraform-linux.tfstate" app_service_url
terraform output -state="terraform-linux.tfstate" azure_portal_url
```

## 🔄 Managing Resources

### Update Windows App Service
```bash
# Make changes to windows.tfvars
terraform plan -var-file="windows.tfvars" -state-out="terraform-windows.tfstate"
terraform apply -var-file="windows.tfvars" -state="terraform-windows.tfstate"
```

### Update Linux App Service
```bash
# Make changes to linux.tfvars
terraform plan -var-file="linux.tfvars" -state-out="terraform-linux.tfstate"
terraform apply -var-file="linux.tfvars" -state="terraform-linux.tfstate"
```

### Destroy Specific Deployment
```bash
# Destroy Windows
terraform destroy -var-file="windows.tfvars" -state="terraform-windows.tfstate"

# Destroy Linux
terraform destroy -var-file="linux.tfvars" -state="terraform-linux.tfstate"
```

## 📝 Important Notes

1. **Different Instance Numbers**: Notice `instance_number` is "001" for Windows and "002" for Linux
   - This ensures unique resource names: `app-webapp-prod-eus-001` vs `app-webapp-prod-eus-002`

2. **Separate State Files**: Using different state files prevents conflicts
   - Windows: `terraform-windows.tfstate`
   - Linux: `terraform-linux.tfstate`

3. **Shared Resources**: Both deployments share:
   - Resource Group (existing data source)
   - Same App Service Plan (which supports both Windows and Linux if you create separate plans)

4. **App Service Plan Consideration**: 
   - One App Service Plan can only host apps of the same OS type
   - Both use separate App Service Plans due to different instance numbers

## 🎯 Quick Reference

| Action | Windows Command | Linux Command |
|--------|----------------|---------------|
| Plan | `terraform plan -var-file="windows.tfvars" -out=windows.tfplan` | `terraform plan -var-file="linux.tfvars" -out=linux.tfplan` |
| Apply | `terraform apply -state="terraform-windows.tfstate" windows.tfplan` | `terraform apply -state="terraform-linux.tfstate" linux.tfplan` |
| Output | `terraform output -state="terraform-windows.tfstate"` | `terraform output -state="terraform-linux.tfstate"` |
| Destroy | `terraform destroy -var-file="windows.tfvars" -state="terraform-windows.tfstate"` | `terraform destroy -var-file="linux.tfvars" -state="terraform-linux.tfstate"` |

## 🔒 State File Management

**Backup State Files**:
```bash
# Before making changes
cp terraform-windows.tfstate terraform-windows.tfstate.backup
cp terraform-linux.tfstate terraform-linux.tfstate.backup
```

**Remote State (Production)**:
For production, consider using remote state backend:
```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "stterraformstate001"
    container_name       = "tfstate"
    key                  = "windows-app-service.terraform.tfstate"  # or linux-app-service.terraform.tfstate
  }
}
```

## ✅ Verification Steps

After deployment:

1. **Check Azure Portal**:
   - Both App Services should be visible
   - Names: `app-webapp-prod-eus-001` (Windows) and `app-webapp-prod-eus-002` (Linux)

2. **Test Applications**:
   ```bash
   # Get URLs
   WINDOWS_URL=$(terraform output -state="terraform-windows.tfstate" -raw app_service_url)
   LINUX_URL=$(terraform output -state="terraform-linux.tfstate" -raw app_service_url)
   
   # Test (when apps are deployed)
   curl $WINDOWS_URL
   curl $LINUX_URL
   ```

3. **Check Resources**:
   ```bash
   az webapp list --query "[?contains(name, 'webapp-prod-eus')].{Name:name, State:state, OS:kind}" -o table
   ```
