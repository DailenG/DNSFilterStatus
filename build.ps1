<#
.SYNOPSIS
    Builds and packages the DNSFilterStatus module for local testing or PowerShell Gallery publication.

.DESCRIPTION
    Stages the module files to a clean 'out/DNSFilterStatus' subdirectory, excluding Git metadata
    and test suites to prevent publishing unnecessary files to the PowerShell Gallery.
    Optionally publishes the staged module to the PowerShell Gallery.

.PARAMETER CleanOnly
    Removes the 'out/' directory and exits without staging.

.PARAMETER Publish
    Publishes the staged module to the PowerShell Gallery.

.PARAMETER NuGetApiKey
    The API key for publishing to the PowerShell Gallery. Required if -Publish is specified and not pre-configured.

.EXAMPLE
    .\build.ps1
    Builds and stages the module to .\out\DNSFilterStatus.

.EXAMPLE
    .\build.ps1 -Publish -NuGetApiKey 'my-api-key'
    Builds, stages, and publishes the module to the PowerShell Gallery.
#>

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [switch]$CleanOnly,

    [Parameter(Mandatory = $false)]
    [switch]$Publish,

    [Parameter(Mandatory = $false)]
    [string]$NuGetApiKey
)

$ErrorActionPreference = 'Stop'

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "       DNSFilterStatus Module Build Tool  " -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

$stagingRoot = Join-Path $PSScriptRoot "out"
$stagingPath = Join-Path $stagingRoot "DNSFilterStatus"

# 1. Clean Staging Directory
if (Test-Path $stagingRoot) {
    Write-Host "Cleaning existing staging directory at: $stagingRoot" -ForegroundColor Gray
    Remove-Item -Path $stagingRoot -Recurse -Force -ErrorAction SilentlyContinue
}

if ($CleanOnly) {
    Write-Host "[SUCCESS] Cleaned build artifacts." -ForegroundColor Green
    exit 0
}

# 2. Re-create Staging Directory
Write-Host "Staging module to: $stagingPath" -ForegroundColor Gray
New-Item -ItemType Directory -Path $stagingPath -Force | Out-Null

# 3. Define components to include (excluding tests and git metadata)
$componentsToInclude = @(
    "Private"
    "Public"
    "DNSFilterStatus.psd1"
    "DNSFilterStatus.psm1"
    "LICENSE"
    "README.md"
    "CHANGELOG.md"
)

# 4. Copy components
foreach ($item in $componentsToInclude) {
    $src = Join-Path $PSScriptRoot $item
    if (Test-Path $src) {
        $dest = Join-Path $stagingPath $item
        if (Test-Path $src -PathType Container) {
            Copy-Item -Path $src -Destination $stagingPath -Recurse -Force
        } else {
            Copy-Item -Path $src -Destination $dest -Force
        }
        Write-Host "  [+] Staged $item" -ForegroundColor DarkGray
    } else {
        Write-Warning "Required component not found: $item"
    }
}

Write-Host "`n[SUCCESS] Module staged successfully at: $stagingPath" -ForegroundColor Green

# 5. Validate the manifest before offering to publish
try {
    Test-ModuleManifest -Path (Join-Path $stagingPath "DNSFilterStatus.psd1") -ErrorAction Stop | Out-Null
    Write-Host "[SUCCESS] Module manifest is valid." -ForegroundColor Green
} catch {
    Write-Error "Module manifest validation failed: $_"
    exit 1
}

# 6. Handle Publication
if ($Publish) {
    Write-Host ""
    Write-Host "Preparing to publish to PowerShell Gallery..." -ForegroundColor Cyan

    if ([string]::IsNullOrWhiteSpace($NuGetApiKey)) {
        $NuGetApiKey = Read-Host -Prompt "Enter your PowerShell Gallery NuGet API Key"
        if ([string]::IsNullOrWhiteSpace($NuGetApiKey)) {
            Write-Error "A NuGet API Key is required for publication."
            exit 1
        }
    }

    try {
        Write-Host "Publishing staged module to PowerShell Gallery using Publish-PSResource..." -ForegroundColor Yellow
        Publish-PSResource -Path $stagingPath -ApiKey $NuGetApiKey -Repository PSGallery -Verbose -ErrorAction Stop
        Write-Host "[SUCCESS] Module successfully published to PowerShell Gallery!" -ForegroundColor Green
    } catch {
        Write-Error "Failed to publish module: $_"
    }
} else {
    Write-Host ""
    Write-Host "To publish this staged module to the PowerShell Gallery, run:" -ForegroundColor Yellow
    Write-Host "  Publish-PSResource -Path (Resolve-Path '.\out\DNSFilterStatus').Path -ApiKey YOUR_API_KEY -Repository PSGallery -Verbose" -ForegroundColor Cyan
    Write-Host ""
}
