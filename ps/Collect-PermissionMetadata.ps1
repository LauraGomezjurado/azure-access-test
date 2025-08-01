<#
  Reads a *.scenario.json, fetches live ACLs for every listed file share,
  and writes <same-path>.meta.json  (e.g. laura-prod.scenario.meta.json).
#>

param(
    [Parameter(Mandatory)]
    [string]$ScenarioFile
)

# ---------- sanity checks ----------
if (-not (Test-Path $ScenarioFile)) {
    throw "Scenario file not found: $ScenarioFile"
}

# dot-source helpers
$helper = Join-Path $PSScriptRoot 'Ensure-FileSharePermissions.ps1'
if (-not (Test-Path $helper)) {
    throw "Helper script missing: $helper"
}
. $helper

# ---------- load scenario ----------
$scenario = Get-Content $ScenarioFile -Raw | ConvertFrom-Json

$subsId =  $scenario.subscriptionId
$rg     =  $scenario.resourceGroup
$acct   =  $scenario.storageAccount
$shares =  $scenario.fileShares

# ---------- collect ACLs ----------
$result = foreach ($s in $shares) {
    [pscustomobject]@{
        fileShareName   = $s
        roleAssignments = Get-FileSharePermissions `
                            -SubscriptionId    $subsId `
                            -ResourceGroupName $rg `
                            -StorageAccountName $acct `
                            -FileShareName      $s |
                          Select principalName, principalId, roleDefinitionName
    }
}

# ---------- write meta JSON ----------
$metaPath = [IO.Path]::ChangeExtension($ScenarioFile, 'meta.json')
$result | ConvertTo-Json -Depth 5 | Out-File $metaPath -Encoding UTF8

Write-Host "✅  Permission metadata written to $metaPath"
