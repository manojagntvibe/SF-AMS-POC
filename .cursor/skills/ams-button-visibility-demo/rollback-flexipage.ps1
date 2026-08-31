# Requires -Version 5.1
<#
.SYNOPSIS
  Restore the AMS live-demo starting state on the local FlexiPage.

.DESCRIPTION
  Copies the verified rollback payload (ACIS_Is_Case_Worker = true) onto
  force-app. Org deploy is done by /tickets rollback via Salesforce MCP.
#>
param(
    [string]$RepoRoot = ""
)

$ErrorActionPreference = "Stop"

$here = $PSScriptRoot
& (Join-Path $here "apply-payload.ps1") -Mode rollback -RepoRoot $RepoRoot
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}
Write-Output "ROLLBACK local complete. Org deploy is MCP deploy_metadata from /tickets rollback."
exit 0
