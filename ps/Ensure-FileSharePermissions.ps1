function Get-FileSharePermissions {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$SubscriptionId,
        [Parameter(Mandatory)] [string]$ResourceGroupName,
        [Parameter(Mandatory)] [string]$StorageAccountName,
        [Parameter(Mandatory)] [string]$FileShareName
    )

    # Ensure we’re logged in and on the right sub
    if (-not (az account show -o none 2>$null)) { az login }
    az account set --subscription $SubscriptionId

    # Build the share scope
    $storageId = az storage account show `
        --name $StorageAccountName `
        --resource-group $ResourceGroupName `
        --query id -o tsv
    $scope     = "$storageId/fileServices/default/fileshares/$FileShareName"

    # --include-principal-name  adds both principalName & roleDefinitionName
    az role assignment list `
        --scope $scope `
        --include-principal-name `
        --output json |
        ConvertFrom-Json
}
