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

    It 'references a local file path via $toolsDir, not a URL' {
        $content = Get-Content (Join-Path $script:toolsDir 'chocolateyInstall.ps1') -Raw
        $content | Should -Match '\$toolsDir'
        $content | Should -Not -Match 'https?://'
    }

    It 'a VSIX file is bundled in the tools directory' {
        $vsix = Get-ChildItem -Path $script:toolsDir -Filter '*.vsix'
        $vsix | Should -Not -BeNullOrEmpty
    }
}

Describe 'chocolateyUninstall.ps1' {
    It 'calls Uninstall-VSCodeExtension' {
        $content = Get-Content (Join-Path $script:toolsDir 'chocolateyUninstall.ps1') -Raw
        $content | Should -Match 'Uninstall-VSCodeExtension'
    }
}
