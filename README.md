# vscode-extension-package-examples

> **Demonstration repository** — This repo is a presentation aid for showcasing good source-control practices when maintaining [Chocolatey](https://chocolatey.org/) packages for VS Code extensions.

> [!IMPORTANT]
> The scripts in this repository require the **[VSCodeMarketplace](https://www.powershellgallery.com/packages/VSCodeMarketplace)** PowerShell module. Install it before running anything:
> ```powershell
> Install-Module -Name VSCodeMarketplace
> ```

It was built as a companion to a conference talk and is intentionally kept small so that the moving parts are easy to follow. Three packages are included — `gitlens.vscode`, `gitlens.vscode-internalized`, and `gitlens.vscode-embedded` — all wrapping the [GitLens VS Code extension](https://marketplace.visualstudio.com/items?itemName=eamodio.gitlens), used purely to illustrate the workflow patterns described below.

---

## What this repo demonstrates

| Topic | Where to look |
|---|---|
| Chocolatey package layout | `gitlens.vscode/` |
| Automatic updates with Chocolatey-AU | `gitlens.vscode/update.ps1` |
| Internalized package (internal artifact server) | `gitlens.vscode-internalized/` |
| Embedded package (VSIX bundled inside the nupkg) | `gitlens.vscode-embedded/` |
| GitHub Actions CI/CD for package updates | `action.yml` |
| Pester test harness | `gitlens.vscode/tools/gitlens.vscode.Tests.ps1` |
| Tests excluded from the nupkg via nuspec | `gitlens.vscode/gitlens.vscode.nuspec` |
| Local test runner helper | `Invoke-Tests.ps1` |

---

## Repository layout

```
vscode-extension-package-examples/
├── action.yml                                  # Example GitHub Actions workflow (see note below)
├── gitlens.vscode/
│   ├── gitlens.vscode.nuspec                   # Package metadata
│   ├── update.ps1                              # Chocolatey-AU update script
│   └── tools/
│       ├── chocolateyInstall.ps1
│       ├── chocolateyUninstall.ps1
│       └── gitlens.vscode.Tests.ps1            # Pester tests
├── gitlens.vscode-internalized/
│   ├── gitlens.vscode-internalized.nuspec      # Package metadata
│   └── tools/
│       ├── chocolateyInstall.ps1               # Downloads VSIX from internal server
│       ├── chocolateyUninstall.ps1
│       └── gitlens.vscode-internalized.Tests.ps1  # Pester tests
├── gitlens.vscode-embedded/
│   ├── gitlens.vscode-embedded.nuspec          # Package metadata
│   └── tools/
│       ├── chocolateyInstall.ps1               # Installs VSIX bundled inside the nupkg
│       ├── chocolateyUninstall.ps1
│       └── gitlens.vscode-embedded.Tests.ps1   # Pester tests
└── Invoke-Tests.ps1                            # Wrapper that runs Pester with optional NUnit XML output
```

---

## Key concepts

### Chocolatey-AU — automatic package updates

The `gitlens.vscode` package contains an `update.ps1` that uses the [Chocolatey-AU](https://github.com/chocolatey-community/chocolatey-au) module. Two functions drive the update loop:

- **`au_GetLatest`** — queries the VS Code Marketplace and returns the latest version and VSIX download URL.
- **`au_SearchReplace`** — applies regex substitutions to `chocolateyInstall.ps1` (swapping in the new download URL) so the package always references the newest release.

Running `update.ps1` locally will check for a new version and, if one is found, update the source files and produce a `.nupkg` ready to push.

### Internalized package

The `gitlens.vscode-internalized` package shows what the install script looks like after a package has been *internalized*. Instead of downloading the VSIX directly from the public VS Code Marketplace, it fetches from an internal artifact server (e.g. ProGet). _This method should be used when the installation media or package assets (zips, scripts, other files) will cause the resultant Chocolatey package filesize to total more than 2GB. For all other cases, embedded packages are the recommended approach._

Key differences from the standard package:
- `chocolateyInstall.ps1` calls `Get-ChocolateyWebFile` to download the VSIX from an internal URL, then passes the local file path to `Install-VSCodeExtension`.
- No `update.ps1` — internalized packages are typically re-internalized as part of a separate pipeline rather than auto-updated via AU.

### Embedded package

The `gitlens.vscode-embedded` package takes internalization one step further — the VSIX file is bundled directly *inside* the `.nupkg` itself rather than being downloaded at install time. This makes the package fully self-contained with zero network requirements during installation. This is the recommended pattern for organizations, including air-gapped or highly regulated environments.

How it works:
- The VSIX is placed in the `tools/` directory before packing.
- The nuspec's `<files>` element includes `tools\**`, so the VSIX travels inside the `.nupkg` when `choco pack` runs.
- `chocolateyInstall.ps1` resolves the VSIX path using `$toolsDir` (where Chocolatey extracts the package on the target machine) and calls `Install-VSCodeExtension` directly — no download step at all.

This is the most suitable pattern for truly air-gapped machines that have no outbound network access.

### GitHub Actions workflow

> **Note:** `action.yml` is stored at the repository root in this example repo so it does not execute here. To use it in your own repository, copy it to `.github/workflows/action.yml` — that is the path GitHub requires to detect and run workflow files.

The workflow runs on a daily schedule (and can be triggered manually via `workflow_dispatch`). For each package in the matrix it:

1. Checks out the repo.
2. Installs the Chocolatey-AU PowerShell module.
3. Runs `update.ps1` to detect and apply any new version.
4. Executes the Pester test suite via `Invoke-Tests.ps1` and publishes the results as a GitHub check.
5. Pushes the updated `.nupkg` to the configured Chocolatey feed if a new version was found.
6. Commits and pushes the changed `.nuspec` and install scripts back to `main` so the repo always reflects the current package state.

Required repository secrets:

| Secret | Purpose |
|---|---|
| `REPO_PUSH_TOKEN` | API key used to authenticate the `choco push` to your feed |
| `CHOCO_PUSH_URL` | Base URL of your Chocolatey feed (e.g. `https://proget.example.com/choco/internal`) |

#### Setting up a Self-Hosted Windows runner

The workflow targets `runs-on: self-hosted`. A self-hosted runner is required because your internal Chocolatey feed is not reachable from GitHub-hosted runners — the `choco push` step needs a machine that has network access to your private feed. Chocolatey CLI must be installed on the runner so that `choco push` is available.

**Prerequisites on the runner machine:**
- Windows (Windows Server 2019+ or Windows 10/11)
- [Chocolatey CLI](https://chocolatey.org/install) installed and available on `PATH`
- PowerShell 7+ (`pwsh`) installed — the workflow defaults to `pwsh` via `defaults.run.shell`; if you want to use Windows PowerShell instead, change that value to `powershell` in `action.yml`
- Network access to your internal Chocolatey feed

**Registering the runner:**

1. In your GitHub repository go to **Settings → Actions → Runners → New self-hosted runner**.
2. Select **Windows** and **x64**.
3. Follow the displayed script to download the runner agent, then run `config.cmd` with the URL and token shown in the GitHub UI. The configuration wizard will prompt you through the setup, including whether to install the runner as a Windows service:

```powershell
# Example — copy the exact commands shown in the GitHub UI for your repo
mkdir actions-runner; cd actions-runner
Invoke-WebRequest -Uri https://github.com/actions/runner/releases/download/vX.Y.Z/actions-runner-win-x64-X.Y.Z.zip -OutFile actions-runner-win-x64.zip
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory("$PWD/actions-runner-win-x64.zip", "$PWD")
.\config.cmd --url https://github.com/<org>/<repo> --token <REGISTRATION_TOKEN>
```

4. Verify the runner appears as **Idle** under **Settings → Actions → Runners** before triggering the workflow.

> **Important:** Chocolatey CLI must be installed on the runner before the workflow runs. The `choco push` step requires it, and it must have network access to your internal feed.

---

### Keeping tests in source without shipping them in the package

Every package in this repo stores its Pester test file inside the `tools/` directory alongside the install scripts. This keeps tests next to the code they cover and makes them easy to run locally or in CI — but you don't want those test files ending up on end-user machines inside the installed `.nupkg`.

The nuspec `<files>` element handles this with its `exclude` attribute:

```xml
<files>
  <file src="tools\**" target="tools" exclude="tools\*.Tests.ps1" />
</files>
```

- `src="tools\**"` — include everything under `tools/` when packing.
- `target="tools"` — place those files in the `tools/` directory inside the `.nupkg`.
- `exclude="tools\*.Tests.ps1"` — but strip out any file matching `*.Tests.ps1` before the package is built.

The result is that `choco pack` produces a `.nupkg` that contains only the install/uninstall scripts (and any bundled assets like a VSIX), while the test files remain in source control and available for CI — they simply never make it into the package that gets pushed to your feed.

---

### Pester test harness

Each package has a `*.Tests.ps1` file containing a small [Pester v5](https://pester.dev/) suite that validates the package scripts are well-formed before anything is pushed. Tests are driven by `Invoke-Tests.ps1`, which configures Pester and optionally writes NUnit XML output for CI test-result publishing.

Run the tests locally:

```powershell
# Standard package
.\Invoke-Tests.ps1 -Path .\gitlens.vscode\tools\gitlens.vscode.Tests.ps1

# Internalized package
.\Invoke-Tests.ps1 -Path .\gitlens.vscode-internalized\tools\gitlens.vscode-internalized.Tests.ps1

# Embedded package
.\Invoke-Tests.ps1 -Path .\gitlens.vscode-embedded\tools\gitlens.vscode-embedded.Tests.ps1
```
