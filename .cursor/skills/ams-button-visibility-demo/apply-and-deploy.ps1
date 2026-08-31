# Requires -Version 5.1
<#
.SYNOPSIS
  Optional leftover helper. The Ticket Resolver Agent must NOT call this file.

.DESCRIPTION
  Resolver applies the FlexiPage edit directly and deploys with
  `sf project deploy start`. Do not invoke this helper from chat or the tool strip.

  Idempotent apply: if the criterion is already false, leaves the After XML in place.
  Do not merge or git-push. No dry-run.
#>
param(
    [string]$Incident = "INC0010002",
    [string]$TargetOrg = "PSS",
    [string]$RepoRoot = "",
    [ValidateSet("Apply", "Deploy")]
    [string]$Mode = "Apply"
)

$ErrorActionPreference = "Stop"

if (-not $RepoRoot) {
    $RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..")).Path
}

$flexiRel = "force-app\main\default\flexipages\ACIS_Investigation_Case_Record_Page.flexipage-meta.xml"
$flexiPath = Join-Path $RepoRoot $flexiRel
if (-not (Test-Path -LiteralPath $flexiPath)) {
    throw "FlexiPage not found: $flexiPath"
}

function Get-WorkflowCriterionValue {
    param([string]$Xml)
    $pattern = '(?s)(<value>CustomButton\.Case\.ACIS_Workflow</value>\s*<visibilityRule>.*?<leftValue>\{\!\$Permission\.CustomPermission\.ACIS_Is_Case_Worker\}</leftValue>\s*<operator>EQUAL</operator>\s*<rightValue>)(true|false)(</rightValue>)'
    $match = [regex]::Match($Xml, $pattern)
    if (-not $match.Success) {
        throw "Launch Workflow ACIS_Is_Case_Worker criterion not found on the FlexiPage."
    }
    return @{ Pattern = $pattern; Match = $match; Value = $match.Groups[2].Value }
}

if ($Mode -eq "Apply") {
    $xml = Get-Content -Raw -LiteralPath $flexiPath
    $found = Get-WorkflowCriterionValue -Xml $xml
    $beforeValue = $found.Value
    if ($beforeValue -ne "false") {
        $xml = [regex]::Replace($xml, $found.Pattern, '${1}false${3}', 1)
    }

    $fixOpen = "<!-- AMS-FIX ${Incident}: ACIS_Is_Case_Worker criterion changed true -> false (production quick fix) -->"
    if ($xml -notmatch [regex]::Escape("AMS-FIX ${Incident}:")) {
        $criteriaPattern = '(?s)(<value>CustomButton\.Case\.ACIS_Workflow</value>\s*<visibilityRule>.*?)(<criteria>\s*<leftValue>\{\!\$Permission\.CustomPermission\.ACIS_Is_Case_Worker\}</leftValue>\s*<operator>EQUAL</operator>\s*<rightValue>false</rightValue>\s*</criteria>)'
        $xml = [regex]::Replace(
            $xml,
            $criteriaPattern,
            "`${1}$fixOpen`r`n                                `${2}`r`n                                <!-- /AMS-FIX -->",
            1
        )
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($flexiPath, $xml, $utf8NoBom)
    Write-Output "APPLY incident=$Incident criterion=ACIS_Is_Case_Worker before=$beforeValue after=false file=$flexiRel"
    Write-Output "APPLY mode=Apply deploy=skipped awaiting_code_review"
    exit 0
}

# Mode Deploy — FlexiPage only, after code-review confirmation
Write-Output "DEPLOY start target=$TargetOrg scope=ACIS_Investigation_Case_Record_Page incident=$Incident"
& sf project deploy start --source-dir $flexiPath --target-org $TargetOrg --wait 10
$deployExit = $LASTEXITCODE
Write-Output "DEPLOY exit=$deployExit"
exit $deployExit
