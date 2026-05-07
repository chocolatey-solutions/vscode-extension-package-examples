function global:au_GetLatest {
    $LatestRelease = Find-VSCodeExtension -ExtensionId eamodio.gitlens

    @{
        Version = $LatestRelease.version
        URL     = $LatestRelease.VsixUrl
    }
}

function global:au_SearchReplace {
    @{
        ".\tools\chocolateyInstall.ps1" = @{
            "(?i)(^\s*Url\s*=\s*)('.*')" = "`$1'$($Latest.URL)'"
        }
    }
}

update -ChecksumFor none -NoCheckChocoVersion -Verbose