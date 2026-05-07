$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

try {

    $installVSCodeExtensionSplat = @{
        Url            = 'https://marketplace.visualstudio.com/_apis/public/gallery/publishers/eamodio/vsextensions/gitlens/2026.4.205/vspackage'
        CodeExecutable = (Get-Command code).Source
    }

    Install-VSCodeExtension @installVSCodeExtensionSplat
}
catch {
    throw $error[0]
}