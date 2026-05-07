$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$filePath = Join-Path $toolsDir -ChildPath 'eamodio.gitlens-2026.4.205.vsix'

try {

    $installVSCodeExtensionSplat = @{
        File            = $filePath
        CodeExecutable = (Get-Command code).Source
    }

    Install-VSCodeExtension @installVSCodeExtensionSplat
}
catch {
    throw $error[0]
}