<#
.SYNOPSIS
    Provides functions to check and create Azure resource groups.

.DESCRIPTION
    This PowerShell script provides two separate functions:
    - Test-ResourceGroupExists: Checks if a resource group exists and returns a boolean
    - New-ResourceGroup: Creates a new resource group

.EXAMPLE
    # Import the functions
    . .\Ensure-ResourceGroup.ps1
    
    # Check if resource group exists
    $exists = Test-ResourceGroupExists -SubscriptionId "12345678-1234-1234-1234-123456789012" -ResourceGroupName "myResourceGroup"
    
.EXAMPLE
    # Import the functions
    . .\Ensure-ResourceGroup.ps1
    
    # Create a new resource group
    New-ResourceGroup -SubscriptionId "12345678-1234-1234-1234-123456789012" -ResourceGroupName "myResourceGroup" -Location "East US"
#>

function Test-ResourceGroupExists {
    <#
    .SYNOPSIS
        Checks if an Azure resource group exists.

    .PARAMETER SubscriptionId
        The Azure subscription ID where the resource group should be located.

    .PARAMETER ResourceGroupName
        The name of the Azure resource group to check.

    .OUTPUTS
        [bool] True if the resource group exists, False otherwise.
    #>
    param (
        [Parameter(Mandatory = $true)]
        [string]$SubscriptionId,

        [Parameter(Mandatory = $true)]
        [string]$ResourceGroupName
    )

    # Ensure Azure CLI is logged in
    Write-Host "🔐 Checking Azure CLI authentication..." -ForegroundColor Yellow
    az account show > $null 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "🚪 Not logged in to Azure CLI. Initiating login..." -ForegroundColor Yellow
        az login
    }

    # Set the subscription
    Write-Host "🎯 Setting subscription context..." -ForegroundColor Yellow
    az account set --subscription $SubscriptionId

    # Check if resource group exists
    Write-Host "🔍 Checking if resource group '$ResourceGroupName' exists..." -ForegroundColor Yellow
    az group show --name $ResourceGroupName --output none 2>$null
    $resourceGroupExists = $LASTEXITCODE -eq 0

    if ($resourceGroupExists) {
        Write-Host "✅ Resource group '$ResourceGroupName' exists." -ForegroundColor Green
        return $true
    }
    else {
        Write-Host "❌ Resource group '$ResourceGroupName' does not exist." -ForegroundColor Red
        return $false
    }
}

function New-ResourceGroup {
    <#
    .SYNOPSIS
        Creates a new Azure resource group.

    .PARAMETER SubscriptionId
        The Azure subscription ID where the resource group should be created.

    .PARAMETER ResourceGroupName
        The name of the Azure resource group to create.

    .PARAMETER Location
        The Azure location where the resource group should be created.
        Default is "East US".

    .OUTPUTS
        [bool] True if the resource group was created successfully, exits with error if failed.
    #>
    param (
        [Parameter(Mandatory = $true)]
        [string]$SubscriptionId,

        [Parameter(Mandatory = $true)]
        [string]$ResourceGroupName,

        [Parameter(Mandatory = $false)]
        [string]$Location = "East US"
    )

    # Ensure Azure CLI is logged in
    Write-Host "🔐 Checking Azure CLI authentication..." -ForegroundColor Yellow
    az account show > $null 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "🚪 Not logged in to Azure CLI. Initiating login..." -ForegroundColor Yellow
        az login
    }

    # Set the subscription
    Write-Host "🎯 Setting subscription context..." -ForegroundColor Yellow
    az account set --subscription $SubscriptionId

    # Create the resource group
    Write-Host "🏗️ Creating resource group '$ResourceGroupName' in location '$Location'..." -ForegroundColor Yellow
    az group create --name $ResourceGroupName --location $Location --output none

    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Successfully created resource group: $ResourceGroupName" -ForegroundColor Green
        return $true
    }
    else {
        Write-Host "❌ Failed to create resource group: $ResourceGroupName" -ForegroundColor Red
        exit 1
    }
}
