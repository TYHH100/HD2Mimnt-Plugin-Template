param(
    [Parameter(Mandatory = $true)]
    [string]$SdkPackagePath
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $SdkPackagePath)) {
    throw "PluginSDK package not found: $SdkPackagePath"
}

$packageDirectory = Join-Path $PSScriptRoot "DotNet/packages"
New-Item -ItemType Directory -Path $packageDirectory -Force | Out-Null
$destination = Join-Path $packageDirectory (Split-Path $SdkPackagePath -Leaf)
Copy-Item $SdkPackagePath $destination -Force
Write-Host "Copied PluginSDK package to $destination"
