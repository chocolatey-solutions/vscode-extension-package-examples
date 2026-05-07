[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$Path,

    [Parameter()]
    [string]$OutputFile
)

$config = New-PesterConfiguration
$config.Run.Path         = (Resolve-Path -Path $Path).Path
$config.Run.Exit         = $true
$config.Output.Verbosity = 'Detailed'

if ($OutputFile) {
    if ($OutputFile | Split-Path | Where-Object { $_ -and -not (Test-Path $_) }) {
        New-Item -ItemType Directory -Path ($OutputFile | Split-Path) | Out-Null
    }
    $config.TestResult.Enabled      = $true
    $config.TestResult.OutputFormat = 'NUnitXml'
    $config.TestResult.OutputPath   = $OutputFile
}

Invoke-Pester -Configuration $config
