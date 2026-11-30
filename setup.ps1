<#
.SYNOPSIS
    One-time setup for a project created from the Unity URP template.

.DESCRIPTION
    Run once, from the root of a fresh clone of a repository created from the
    template. It fills in the project name, GitHub owner, Unity version, and
    date across the docs; sets the product identity in ProjectSettings; creates
    the private <ProjectName>-ThirdParty repository and adds it as the
    Assets/ThirdParty submodule; replaces the template README; deletes itself;
    then commits and pushes.

    Every step checks its state first, so if a step fails you can fix the cause
    and run the script again: it resumes. Changes to your global git config are
    shown and confirmed before they are applied.

.PARAMETER Company
    Company name for Player Settings. Defaults to the GitHub owner.

.EXAMPLE
    .\setup.ps1

.EXAMPLE
    .\setup.ps1 -Company "Acme Games"
#>
[CmdletBinding()]
param(
    [string]$Company
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2.0

$TokenNames = @('PROJECT_NAME', 'GITHUB_OWNER', 'UNITY_VERSION', 'SETUP_DATE')
$TokenPattern = '\{\{(' + ($TokenNames -join '|') + ')\}\}'
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$ThirdPartyPath = 'Assets/ThirdParty'

function Write-Step([string]$Message) {
    Write-Host ''
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Write-Info([string]$Message) {
    Write-Host "    $Message"
}

function Stop-Setup([string]$Message) {
    Write-Host ''
    Write-Host "Setup stopped: $Message" -ForegroundColor Red
    Write-Host 'Fix the cause and run .\setup.ps1 again; it resumes where it stopped.'
    exit 1
}

# Runs a native command, captures its output, and stops setup on a non-zero
# exit code unless -AllowFailure is given.
function Invoke-Native {
    param(
        [string]$Exe,
        [string[]]$ArgumentList,
        [switch]$AllowFailure
    )
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $lines = & $Exe @ArgumentList 2>&1 | ForEach-Object { "$_" }
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousPreference
    }
    $text = (@($lines) -join "`n").Trim()
    if (-not $AllowFailure -and $exitCode -ne 0) {
        Stop-Setup ("'{0} {1}' failed (exit code {2}):`n{3}" -f $Exe, ($ArgumentList -join ' '), $exitCode, $text)
    }
    return [pscustomobject]@{ ExitCode = $exitCode; Output = $text }
}

function Get-FullPath([string]$RelativePath) {
    return [System.IO.Path]::Combine($script:RepoRoot, $RelativePath)
}

# Tracked Markdown files (except this script) that still contain setup tokens.
function Get-FilesWithTokens {
    $listed = (Invoke-Native git @('-c', 'core.quotePath=false', 'ls-files', '--', '*.md')).Output
    $result = @()
    foreach ($file in ($listed -split "`n")) {
        if (-not $file) { continue }
        $path = Get-FullPath $file
        if (-not (Test-Path -LiteralPath $path)) { continue }
        if ([System.IO.File]::ReadAllText($path) -match $TokenPattern) { $result += $file }
    }
    return $result
}

function Test-SubmoduleConfigured {
    $gitmodules = Get-FullPath '.gitmodules'
    if (-not (Test-Path -LiteralPath $gitmodules)) { return $false }
    return ([System.IO.File]::ReadAllText($gitmodules) -match "path\s*=\s*$([regex]::Escape($ThirdPartyPath))")
}

function Set-YamlValue([string]$Text, [string]$Key, [string]$Value) {
    $safeValue = $Value.Replace('$', '$$')
    return [regex]::Replace($Text, "(?m)^(  $Key`: )[^\r\n]*", ('${1}' + $safeValue))
}

# Git only allows [attr] macros in a repository's top-level .gitattributes. The
# ThirdParty repository is checked out as a submodule, where the outer
# repository sees its .gitattributes as a nested file and warns about macros,
# so the seeded copy has every macro expanded inline.
function ConvertTo-MacroFreeAttributes([string]$Text) {
    $lines = $Text -split "\r?\n"
    $macros = @{}
    foreach ($line in $lines) {
        if ($line -match '^\[attr\](?<name>\S+)\s+(?<value>.+)$') {
            $macros[$Matches['name']] = $Matches['value'].Trim()
        }
    }
    $output = @('# Macro-free copy of the main repository''s .gitattributes, for use inside a submodule.')
    foreach ($line in $lines) {
        if ($line -match '^\s*#?\s*\[attr\]' -or $line -match '^#.*macros') { continue }
        if ($line -match '^\s*(#|$)') { $output += $line; continue }
        $parts = @($line.Trim() -split '\s+')
        if ($parts.Count -lt 2) { $output += $line; continue }
        $attributes = foreach ($part in $parts[1..($parts.Count - 1)]) {
            if ($macros.ContainsKey($part)) { $macros[$part] } else { $part }
        }
        $output += ($parts[0].PadRight(24) + ($attributes -join ' '))
    }
    return (($output -join "`n").TrimEnd() + "`n")
}

function Confirm-GlobalChange([string]$Title, [string[]]$Commands) {
    Write-Host ''
    Write-Host "    $Title" -ForegroundColor Yellow
    Write-Host '    This changes your GLOBAL git config (~/.gitconfig) by running:'
    foreach ($command in $Commands) { Write-Host "      $command" }
    try {
        $answer = Read-Host '    Apply these changes to your global git config? [y/N]'
    }
    catch {
        $answer = ''
    }
    return ($answer -match '^(y|yes)$')
}

# --- Prerequisites ---------------------------------------------------------

Write-Step 'Checking prerequisites'

foreach ($tool in @('git', 'gh')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        Stop-Setup "'$tool' is not installed or not on PATH."
    }
}

$rootResult = Invoke-Native git @('rev-parse', '--show-toplevel') -AllowFailure
if ($rootResult.ExitCode -ne 0) {
    Stop-Setup 'Run this script from inside the cloned project repository.'
}
$script:RepoRoot = [System.IO.Path]::GetFullPath($rootResult.Output)
Set-Location -LiteralPath $script:RepoRoot

if ((Invoke-Native git @('lfs', 'version') -AllowFailure).ExitCode -ne 0) {
    Stop-Setup 'Git LFS is not installed. Install it from https://git-lfs.com/.'
}
if ((Invoke-Native gh @('auth', 'status') -AllowFailure).ExitCode -ne 0) {
    Stop-Setup "The GitHub CLI is not signed in. Run 'gh auth login'."
}

$originResult = Invoke-Native git @('remote', 'get-url', 'origin') -AllowFailure
if ($originResult.ExitCode -ne 0) {
    Stop-Setup "This clone has no 'origin' remote."
}
if ($originResult.Output -notmatch 'github\.com[:/](?<owner>[^/]+)/(?<name>[^/]+?)(\.git)?/?$') {
    Stop-Setup "The 'origin' remote is not a GitHub repository: $($originResult.Output)"
}
$Owner = $Matches['owner']
$ProjectName = $Matches['name']

$versionFile = Get-FullPath 'ProjectSettings/ProjectVersion.txt'
if (-not (Test-Path -LiteralPath $versionFile)) {
    Stop-Setup 'ProjectSettings/ProjectVersion.txt is missing.'
}
if ([System.IO.File]::ReadAllText($versionFile) -notmatch 'm_EditorVersion:\s*(?<version>\S+)') {
    Stop-Setup 'Could not read m_EditorVersion from ProjectSettings/ProjectVersion.txt.'
}
$UnityVersion = $Matches['version']

if (-not $Company) { $Company = $Owner }

Write-Info "Project:       $ProjectName"
Write-Info "GitHub owner:  $Owner"
Write-Info "Unity version: $UnityVersion"
Write-Info "Company:       $Company"

# --- Already done? -----------------------------------------------------------

$filesWithTokens = @(Get-FilesWithTokens)
$templateDir = Get-FullPath '.template'
if ($filesWithTokens.Count -eq 0 -and (Test-SubmoduleConfigured) -and -not (Test-Path -LiteralPath $templateDir)) {
    Write-Host ''
    Write-Host 'Already set up, nothing to do.' -ForegroundColor Green
    exit 0
}

# --- Tokens ------------------------------------------------------------------

Write-Step 'Filling in project details'

$tokenValues = @{
    PROJECT_NAME  = $ProjectName
    GITHUB_OWNER  = $Owner
    UNITY_VERSION = $UnityVersion
    SETUP_DATE    = (Get-Date -Format 'yyyy-MM-dd')
}
foreach ($file in $filesWithTokens) {
    $path = Get-FullPath $file
    $text = [System.IO.File]::ReadAllText($path)
    foreach ($name in $TokenNames) {
        $text = $text.Replace('{{' + $name + '}}', $tokenValues[$name])
    }
    [System.IO.File]::WriteAllText($path, $text, $Utf8NoBom)
    Write-Info $file
}
if ($filesWithTokens.Count -eq 0) { Write-Info 'Nothing left to fill in.' }

# --- Product identity ----------------------------------------------------------

Write-Step 'Setting product identity in ProjectSettings'

$projectSettings = Get-FullPath 'ProjectSettings/ProjectSettings.asset'
$settingsText = [System.IO.File]::ReadAllText($projectSettings)
$settingsText = Set-YamlValue $settingsText 'productGUID' ([guid]::NewGuid().ToString('N'))
$settingsText = Set-YamlValue $settingsText 'companyName' $Company
$settingsText = Set-YamlValue $settingsText 'productName' $ProjectName
$settingsText = Set-YamlValue $settingsText 'metroPackageName' $ProjectName
$settingsText = Set-YamlValue $settingsText 'metroApplicationDescription' $ProjectName
[System.IO.File]::WriteAllText($projectSettings, $settingsText, $Utf8NoBom)
Write-Info "productName = $ProjectName, companyName = $Company, new productGUID"

# --- Global git config (confirmed) -------------------------------------------

Write-Step 'Checking global git config'

if ((Invoke-Native git @('config', '--global', '--get', 'filter.lfs.process') -AllowFailure).ExitCode -ne 0) {
    if (Confirm-GlobalChange 'Git LFS is not set up for your user.' @('git lfs install')) {
        Invoke-Native git @('lfs', 'install') | Out-Null
        Write-Info 'Git LFS set up.'
    }
    else {
        Write-Info "Skipped. Run 'git lfs install' yourself before adding binary assets."
    }
}
else {
    Write-Info 'Git LFS is already set up.'
}

if ((Invoke-Native git @('config', '--global', '--get', 'merge.unityyamlmerge.driver') -AllowFailure).ExitCode -ne 0) {
    $yamlMerge = Join-Path $env:ProgramFiles "Unity\Hub\Editor\$UnityVersion\Editor\Data\Tools\UnityYAMLMerge.exe"
    if (Test-Path -LiteralPath $yamlMerge) {
        $driver = "'$($yamlMerge.Replace('\', '/'))' merge -h -p --force %O %B %A %A"
        $commands = @(
            'git config --global merge.unityyamlmerge.name "Unity SmartMerge (UnityYAMLMerge)"',
            "git config --global merge.unityyamlmerge.driver `"$driver`"",
            'git config --global merge.unityyamlmerge.recursive binary'
        )
        if (Confirm-GlobalChange 'The Unity Smart Merge driver is not configured.' $commands) {
            Invoke-Native git @('config', '--global', 'merge.unityyamlmerge.name', 'Unity SmartMerge (UnityYAMLMerge)') | Out-Null
            Invoke-Native git @('config', '--global', 'merge.unityyamlmerge.driver', $driver) | Out-Null
            Invoke-Native git @('config', '--global', 'merge.unityyamlmerge.recursive', 'binary') | Out-Null
            Write-Info 'Unity Smart Merge configured.'
        }
        else {
            Write-Info 'Skipped. See "Merging scenes and prefabs" in CONTRIBUTING.md to set it up later.'
        }
    }
    else {
        Write-Info "Unity $UnityVersion was not found at the default Hub path, so Smart Merge was not configured."
        Write-Info 'See "Merging scenes and prefabs" in CONTRIBUTING.md to set it up.'
    }
}
else {
    Write-Info 'Unity Smart Merge is already configured; left unchanged.'
}

# --- ThirdParty repository ---------------------------------------------------

Write-Step 'Setting up the ThirdParty repository'

$thirdPartyName = "$ProjectName-ThirdParty"
$thirdPartyFull = "$Owner/$thirdPartyName"
$thirdPartyUrl = "https://github.com/$thirdPartyFull.git"

if ((Invoke-Native gh @('repo', 'view', $thirdPartyFull, '--json', 'name') -AllowFailure).ExitCode -ne 0) {
    Invoke-Native gh @('repo', 'create', $thirdPartyFull, '--private', '--description', "Third-party assets for $ProjectName (git submodule)") | Out-Null
    Write-Info "Created private repository $thirdPartyFull."
}
else {
    Write-Info "Repository $thirdPartyFull already exists."
}

$remoteMain = Invoke-Native git @('ls-remote', '--heads', $thirdPartyUrl, 'main')
if (-not $remoteMain.Output) {
    $seedDir = Join-Path ([System.IO.Path]::GetTempPath()) ("thirdparty-seed-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $seedDir | Out-Null
    try {
        $attributes = ConvertTo-MacroFreeAttributes ([System.IO.File]::ReadAllText((Get-FullPath '.gitattributes')))
        [System.IO.File]::WriteAllText((Join-Path $seedDir '.gitattributes'), $attributes, $Utf8NoBom)
        New-Item -ItemType File -Path (Join-Path $seedDir '.gitkeep') | Out-Null
        Invoke-Native git @('-C', $seedDir, 'init', '-q', '-b', 'main') | Out-Null
        Invoke-Native git @('-C', $seedDir, 'add', '-A') | Out-Null
        Invoke-Native git @('-C', $seedDir, 'commit', '-q', '-m', 'chore: initial commit with LFS .gitattributes') | Out-Null
        Invoke-Native git @('-C', $seedDir, 'push', '-q', $thirdPartyUrl, 'main') | Out-Null
    }
    finally {
        Remove-Item -LiteralPath $seedDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Info 'Pushed its initial commit (LFS .gitattributes).'
}
else {
    Write-Info 'It already has a main branch.'
}

if (-not (Test-SubmoduleConfigured)) {
    $placeholder = "$ThirdPartyPath/.gitkeep"
    if ((Invoke-Native git @('ls-files', '--', $placeholder)).Output) {
        Invoke-Native git @('rm', '-q', '--cached', '--', $placeholder) | Out-Null
    }
    $placeholderPath = Get-FullPath $placeholder
    if (Test-Path -LiteralPath $placeholderPath) { Remove-Item -LiteralPath $placeholderPath -Force }
    $folderPath = Get-FullPath $ThirdPartyPath
    if ((Test-Path -LiteralPath $folderPath) -and -not (Get-ChildItem -LiteralPath $folderPath -Force)) {
        Remove-Item -LiteralPath $folderPath -Force
    }
    Invoke-Native git @('submodule', 'add', '-b', 'main', $thirdPartyUrl, $ThirdPartyPath) | Out-Null
    Write-Info "Added $ThirdPartyPath as a submodule tracking main."
}
else {
    Write-Info "$ThirdPartyPath is already a submodule."
}

# --- README and cleanup ------------------------------------------------------

Write-Step 'Replacing the template README and removing setup files'

$projectReadme = Get-FullPath '.template/README.project.md'
if (Test-Path -LiteralPath $projectReadme) {
    Copy-Item -LiteralPath $projectReadme -Destination (Get-FullPath 'README.md') -Force
    # -f: the project README was already filled in and copied to README.md.
    Invoke-Native git @('rm', '-r', '-q', '-f', '--', '.template') | Out-Null
    Write-Info 'README.md now describes the project.'
}
if ((Invoke-Native git @('ls-files', '--', 'setup.ps1')).Output) {
    Invoke-Native git @('rm', '-q', '--', 'setup.ps1') | Out-Null
}
elseif (Test-Path -LiteralPath (Get-FullPath 'setup.ps1')) {
    Remove-Item -LiteralPath (Get-FullPath 'setup.ps1') -Force
}
Write-Info 'Removed setup.ps1 and .template/.'

# --- Commit and push -----------------------------------------------------------

Write-Step 'Committing and pushing'

Invoke-Native git @('add', '-A') | Out-Null
if ((Invoke-Native git @('status', '--porcelain')).Output) {
    $body = "Fill in project name, GitHub owner, Unity version, and dates; set the product identity; add the $thirdPartyName submodule; replace the template README; remove setup files."
    Invoke-Native git @('commit', '-q', '-m', 'chore: set up project from template', '-m', $body) | Out-Null
    Write-Info 'Committed: chore: set up project from template'
}
else {
    Write-Info 'Nothing to commit.'
}
$branch = (Invoke-Native git @('branch', '--show-current')).Output
Invoke-Native git @('push', '-q', '-u', 'origin', $branch) | Out-Null
Write-Info "Pushed $branch to origin."

Write-Host ''
Write-Host "Done. $ProjectName is set up." -ForegroundColor Green
Write-Host "Next: open this folder in Unity Hub with Unity $UnityVersion."
Write-Host 'Teammates clone it with: git clone --recurse-submodules <url>'
