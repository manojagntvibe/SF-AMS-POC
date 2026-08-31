# Requires -Version 5.1
<#
.SYNOPSIS
  Copy a verified FlexiPage payload onto force-app for org deploy.

.PARAMETER Mode
  fix      — Launch Workflow ACIS_Is_Case_Worker = false (triage resolution)
  rollback — Launch Workflow ACIS_Is_Case_Worker = true  (demo start state)
#>
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("fix", "rollback")]
    [string]$Mode,
    [string]$RepoRoot = ""
)

$ErrorActionPreference = "Stop"

if (-not $RepoRoot) {
    $RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..")).Path
}

$payload = Join-Path $RepoRoot ".cursor\skills\ams-button-visibility-demo\payloads\$Mode\ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"
$dest = Join-Path $RepoRoot "force-app\main\default\flexipages\ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"

if (-not (Test-Path -LiteralPath $payload)) {
    throw "Payload not found: $payload"
}

Copy-Item -LiteralPath $payload -Destination $dest -Force
Write-Output "PAYLOAD applied mode=$Mode dest=force-app/main/default/flexipages/ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"
exit 0
