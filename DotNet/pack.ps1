param(
    [ValidateSet("all", "net10.0", "net48")]
    [string]$Target = "all",
    [string]$PluginSdkVersion,
    [string]$OutputPath = (Join-Path $PSScriptRoot "MyPlugin.zip")
)

$ErrorActionPreference = "Stop"
$targets = if ($Target -eq "all") { @("net10.0", "net48") } else { @($Target) }
$stage = Join-Path ([System.IO.Path]::GetTempPath()) "hd2mimnt-plugin-$([guid]::NewGuid().ToString('N'))"

try {
    New-Item -ItemType Directory -Path $stage | Out-Null
    Copy-Item (Join-Path $PSScriptRoot "manifest.json") (Join-Path $stage "manifest.json")

    foreach ($framework in $targets) {
        $buildArguments = @("build", (Join-Path $PSScriptRoot "MyPlugin.csproj"), "--configuration", "Release", "-p:TargetFrameworks=$framework")
        if (-not [string]::IsNullOrWhiteSpace($PluginSdkVersion)) {
            $buildArguments += "-p:PluginSdkVersion=$PluginSdkVersion"
        }
        dotnet @buildArguments
        if ($LASTEXITCODE -ne 0) { throw "Build failed for $framework" }

        $destination = Join-Path $stage $framework
        New-Item -ItemType Directory -Path $destination | Out-Null
        Get-ChildItem (Join-Path $PSScriptRoot "bin/Release/$framework") -Filter "*.dll" |
            Copy-Item -Destination $destination
    }

    $fullOutputPath = [System.IO.Path]::GetFullPath($OutputPath)
    New-Item -ItemType Directory -Path (Split-Path $fullOutputPath -Parent) -Force | Out-Null
    if (Test-Path $fullOutputPath) { Remove-Item $fullOutputPath }
    Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $fullOutputPath
    Write-Host "Created $fullOutputPath"
}
finally {
    if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
}
