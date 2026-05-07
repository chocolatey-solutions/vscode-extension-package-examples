$ErrorActionPreference = 'Stop'
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

$extension = 'eamodio.gitlens'

Uninstall-VSCodeExtension -Extension $extension -CodeExecutable (Get-Command code).Source