BeforeAll {
    # $PSScriptRoot always resolves to the test file's directory in Pester v5,
    # regardless of where Invoke-Pester is called from.
    $script:toolsDir = $PSScriptRoot
}

Describe 'chocolateyInstall.ps1' {
    It 'calls Install-VSCodeExtension' {
        $content = Get-Content (Join-Path $script:toolsDir 'chocolateyInstall.ps1') -Raw
        $content | Should -Match 'Install-VSCodeExtension'
    }

    It 'uses a well-formed VSIX URL' {
        $content = Get-Content (Join-Path $script:toolsDir 'chocolateyInstall.ps1') -Raw
        $content | Should -Match 'https://[^/\s]+/[^\s]+\.vsix'
    }
}

Describe 'chocolateyUninstall.ps1' {
    It 'calls Uninstall-VSCodeExtension' {
        $content = Get-Content (Join-Path $script:toolsDir 'chocolateyUninstall.ps1') -Raw
        $content | Should -Match 'Uninstall-VSCodeExtension'
    }
}
