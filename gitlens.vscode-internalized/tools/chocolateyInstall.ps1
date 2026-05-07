$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$url = 'https://chocolatey.willywonka.dev:8443/repository/artifacts/eamodio.gitlens-2026.4.205.vsix'
$File = Join-Path $toolsDir -ChildPath (Split-Path $url -Leaf)

$getChocolateyWebFileSplat = @{
    PackageName  = $env:ChocolateyPackageName
    FileFullPath = $File
    Url          = $url
}

Get-ChocolateyWebFile @getChocolateyWebFileSplat

$vsix = @{
    File = $File
}

Install-VSCodeExtension @vsix