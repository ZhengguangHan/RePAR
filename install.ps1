# ============================================================================
# RePAR Toolkit Installer (PowerShell)
# Installs skills, agents, commands, and AGENTS.md into your project or global config.
# ============================================================================
#Requires -Version 5.1

[CmdletBinding()]
param(
    [switch]$Uninstall
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
$VERSION    = "1.0.0"

# ============================================================================
# ANSI Color Helpers
# ============================================================================

function Write-Header {
    Write-Host ""
    Write-Host "+==============================================================+" -ForegroundColor Cyan
    Write-Host "|  RePAR Toolkit Installer v$VERSION                            |" -ForegroundColor Cyan
    Write-Host "+==============================================================+" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Step    { param([string]$Msg) Write-Host "[*] $Msg" -ForegroundColor Blue   }
function Write-Success { param([string]$Msg) Write-Host "[+] $Msg" -ForegroundColor Green  }
function Write-Warn    { param([string]$Msg) Write-Host "[!] $Msg" -ForegroundColor Yellow }
function Write-Err     { param([string]$Msg) Write-Host "[x] $Msg" -ForegroundColor Red    }

# ============================================================================
# File/Directory Helpers
# ============================================================================

function Copy-Dir {
    param([string]$Src, [string]$Dst, [string]$Name)

    if (Test-Path $Dst) {
        Write-Warn "$Name already exists at $Dst - overwriting"
        Remove-Item -Recurse -Force $Dst
    }
    Copy-Item -Recurse $Src $Dst
    Write-Success "Installed $Name"
}

function Copy-File {
    param([string]$Src, [string]$Dst, [string]$Name)

    if (Test-Path $Dst) {
        Write-Warn "$Name already exists at $Dst - overwriting"
    }
    Copy-Item -Force $Src $Dst
    Write-Success "Installed $Name"
}

# ============================================================================
# Verify Source Repo
# ============================================================================

function Confirm-Source {
    $missing = $false
    foreach ($item in @('agents', 'skills', 'commands', 'rules\AGENTS.md')) {
        $full = Join-Path $SCRIPT_DIR $item
        if (-not (Test-Path $full)) {
            Write-Err "Missing source: $full"
            $missing = $true
        }
    }
    if ($missing) {
        Write-Err "Source repository is incomplete. Aborting."
        exit 1
    }
}

# ============================================================================
# Environment Selection
# ============================================================================

function Select-Environment {
    Write-Host ""
    Write-Host "Select target environment:" -ForegroundColor White
    Write-Host ""
    Write-Host "  1) Cursor  - Install to .cursor/ directories"
    Write-Host "  2) Claude  - Install to .claude/ and project root"
    Write-Host ""
    $choice = Read-Host "Choose (1/2)"

    switch ($choice) {
        '1' { return 'cursor' }
        '2' { return 'claude' }
        default {
            Write-Err "Invalid choice. Aborting."
            exit 1
        }
    }
}

# ============================================================================
# Scope Selection
# ============================================================================

function Select-Scope {
    Write-Host ""
    Write-Host "Select installation scope:" -ForegroundColor White
    Write-Host ""
    Write-Host "  1) Project  - Install into current project directory"
    Write-Host "  2) Global   - Install into user home (~\.cursor\ or ~\.claude\)"
    Write-Host ""
    $choice = Read-Host "Choose (1/2)"

    switch ($choice) {
        '1' { return 'project' }
        '2' { return 'global'  }
        default {
            Write-Err "Invalid choice. Aborting."
            exit 1
        }
    }
}

# ============================================================================
# Target Directory Resolution
# ============================================================================

function Resolve-TargetBase {
    param([string]$Env, [string]$Scope)

    if ($Scope -eq 'global') {
        if ($Env -eq 'cursor') {
            return Join-Path $HOME '.cursor'
        } else {
            return Join-Path $HOME '.claude'
        }
    } else {
        # Project scope
        if ($Env -eq 'cursor') {
            return Join-Path (Get-Location) '.cursor'
        } else {
            return (Get-Location).Path
        }
    }
}

# ============================================================================
# Component Selection
# ============================================================================

function Select-Components {
    Write-Host ""
    Write-Host "Select components to install:" -ForegroundColor White
    Write-Host ""
    Write-Host "  1) All         - Skills + Agents + Commands + rules/AGENTS.md"
    Write-Host "  2) Skills      - Reusable skill packages (skills/)"
    Write-Host "  3) Agents      - Agent role definitions (agents/)"
    Write-Host "  4) Commands    - Custom slash commands (commands/)"
    Write-Host "  5) AGENTS.md   - Agent orchestration guide"
    Write-Host "  6) Pick & choose (interactive)"
    Write-Host ""
    $choice = Read-Host "Choose (1-6)"

    $result = @{
        Skills   = $false
        Agents   = $false
        Commands = $false
        AgentsMd = $false
    }

    switch ($choice) {
        '1' {
            $result.Skills   = $true
            $result.Agents   = $true
            $result.Commands = $true
            $result.AgentsMd = $true
        }
        '2' { $result.Skills   = $true }
        '3' { $result.Agents   = $true }
        '4' { $result.Commands = $true }
        '5' { $result.AgentsMd = $true }
        '6' {
            Write-Host ""
            $result.Skills   = (Read-Host "  Install skills? (y/n)")   -match '^[Yy]'
            $result.Agents   = (Read-Host "  Install agents? (y/n)")   -match '^[Yy]'
            $result.Commands = (Read-Host "  Install commands? (y/n)") -match '^[Yy]'
            $result.AgentsMd = (Read-Host "  Install AGENTS.md? (y/n)") -match '^[Yy]'
        }
        default {
            Write-Err "Invalid choice. Aborting."
            exit 1
        }
    }

    return $result
}

# ============================================================================
# Installation Functions
# ============================================================================

function Install-Skills {
    param([string]$Env, [string]$Scope, [string]$TargetBase)

    Write-Host ""
    Write-Step "Installing skills..."

    if ($Scope -eq 'global') {
        $sub = if ($Env -eq 'cursor') { '.cursor\skills' } else { '.claude\skills' }
        $skillsDst = Join-Path $HOME $sub
    } else {
        $skillsDst = Join-Path (Get-Location) 'skills'
    }

    if (-not (Test-Path $skillsDst)) { New-Item -ItemType Directory -Force $skillsDst | Out-Null }

    $count = 0
    foreach ($skillDir in Get-ChildItem -Directory (Join-Path $SCRIPT_DIR 'skills')) {
        Copy-Dir $skillDir.FullName (Join-Path $skillsDst $skillDir.Name) "skill: $($skillDir.Name)"
        $count++
    }

    Write-Success "Installed $count skills to $skillsDst"
}

function Install-Agents {
    param([string]$Env, [string]$Scope, [string]$TargetBase)

    Write-Host ""
    Write-Step "Installing agents..."

    if ($Scope -eq 'global') {
        $sub = if ($Env -eq 'cursor') { '.cursor\agents' } else { '.claude\agents' }
        $agentsDst = Join-Path $HOME $sub
    } else {
        $agentsDst = Join-Path (Get-Location) 'agents'
    }

    if (-not (Test-Path $agentsDst)) { New-Item -ItemType Directory -Force $agentsDst | Out-Null }

    $count = 0
    foreach ($agentFile in Get-ChildItem -File (Join-Path $SCRIPT_DIR 'agents') -Filter '*.md') {
        Copy-File $agentFile.FullName (Join-Path $agentsDst $agentFile.Name) "agent: $($agentFile.BaseName)"
        $count++
    }

    Write-Success "Installed $count agents to $agentsDst"
}

function Install-Commands {
    param([string]$Env, [string]$Scope, [string]$TargetBase)

    Write-Host ""
    Write-Step "Installing commands..."

    if ($Scope -eq 'global') {
        $sub = if ($Env -eq 'cursor') { '.cursor\commands' } else { '.claude\commands' }
        $cmdDst = Join-Path $HOME $sub
    } else {
        $sub = if ($Env -eq 'cursor') { '.cursor\commands' } else { '.claude\commands' }
        $cmdDst = Join-Path (Get-Location) $sub
    }

    if (-not (Test-Path $cmdDst)) { New-Item -ItemType Directory -Force $cmdDst | Out-Null }

    $count = 0
    foreach ($cmdFile in Get-ChildItem -File (Join-Path $SCRIPT_DIR 'commands') -Filter '*.md') {
        Copy-File $cmdFile.FullName (Join-Path $cmdDst $cmdFile.Name) "command: $($cmdFile.BaseName)"
        $count++
    }

    Write-Success "Installed $count commands to $cmdDst"
}

function Install-AgentsMd {
    param([string]$Env, [string]$Scope)

    Write-Host ""
    Write-Step "Installing AGENTS.md..."

    if ($Scope -eq 'global') {
        $sub = if ($Env -eq 'cursor') { '.cursor\rules' } else { '.claude\rules' }
        $rulesDir = Join-Path $HOME $sub
    } else {
        $sub = if ($Env -eq 'cursor') { '.cursor\rules' } else { '.claude\rules' }
        $rulesDir = Join-Path (Get-Location) $sub
    }

    if (-not (Test-Path $rulesDir)) { New-Item -ItemType Directory -Force $rulesDir | Out-Null }

    $agentsMdDst = Join-Path $rulesDir 'AGENTS.md'
    Copy-File (Join-Path $SCRIPT_DIR 'rules\AGENTS.md') $agentsMdDst 'AGENTS.md'
}

# ============================================================================
# Summary
# ============================================================================

function Write-Summary {
    param(
        [string]$Env,
        [string]$Scope,
        [hashtable]$Components
    )

    Write-Host ""
    Write-Host "+==============================================================+" -ForegroundColor Cyan
    Write-Host "|  Installation Complete                                       |" -ForegroundColor Cyan
    Write-Host "+==============================================================+" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Environment:  $Env"
    Write-Host "  Scope:        $Scope"
    Write-Host ""
    Write-Host "  Installed:"

    if ($Components.Skills) {
        $cnt = (Get-ChildItem -Directory (Join-Path $SCRIPT_DIR 'skills')).Count
        Write-Host "    + Skills       ($cnt packages)" -ForegroundColor Green
    }
    if ($Components.Agents) {
        $cnt = (Get-ChildItem -File (Join-Path $SCRIPT_DIR 'agents') -Filter '*.md').Count
        Write-Host "    + Agents       ($cnt agents)"   -ForegroundColor Green
    }
    if ($Components.Commands) {
        $cnt = (Get-ChildItem -File (Join-Path $SCRIPT_DIR 'commands') -Filter '*.md').Count
        Write-Host "    + Commands     ($cnt commands)" -ForegroundColor Green
    }
    if ($Components.AgentsMd) {
        Write-Host "    + AGENTS.md    (orchestration guide)" -ForegroundColor Green
    }

    Write-Host ""

    if ($Env -eq 'cursor') {
        Write-Host "  Next steps:" -ForegroundColor Yellow
        Write-Host "    1. Open your project in Cursor"
        Write-Host "    2. Agents and skills are auto-detected"
        Write-Host "    3. Commands available via / in chat"
        Write-Host "    4. See AGENTS.md for orchestration workflows"
    } else {
        Write-Host "  Next steps:" -ForegroundColor Yellow
        Write-Host "    1. Agents are available in your Claude environment"
        Write-Host "    2. Skills provide methodology guidance"
        Write-Host "    3. See AGENTS.md for orchestration workflows"
    }

    Write-Host ""
}

# ============================================================================
# Uninstall
# ============================================================================

function Invoke-Uninstall {
    param([string]$Env, [string]$Scope)

    Write-Host ""
    Write-Step "Uninstalling toolkit..."

    if ($Scope -eq 'global') {
        $sub = if ($Env -eq 'cursor') { '.cursor' } else { '.claude' }
        $base = Join-Path $HOME $sub
        foreach ($sub in @('skills', 'agents', 'commands')) {
            $path = Join-Path $base $sub
            if (Test-Path $path) {
                Remove-Item -Recurse -Force $path
                Write-Success "Removed global $sub"
            }
        }
        $agentsMd = Join-Path $base 'rules\AGENTS.md'
        if (Test-Path $agentsMd) {
            Remove-Item -Force $agentsMd
            Write-Success "Removed global rules\AGENTS.md"
        }
    } else {
        $projectDir = (Get-Location).Path
        foreach ($sub in @('skills', 'agents')) {
            $path = Join-Path $projectDir $sub
            if (Test-Path $path) {
                Remove-Item -Recurse -Force $path
                Write-Success "Removed $sub\"
            }
        }

        $rulesSubDir = if ($Env -eq 'cursor') { '.cursor\rules' } else { '.claude\rules' }
        $agentsMd    = Join-Path $projectDir "$rulesSubDir\AGENTS.md"
        if (Test-Path $agentsMd) {
            Remove-Item -Force $agentsMd
            Write-Success "Removed $rulesSubDir\AGENTS.md"
        }

        $cmdSubDir = if ($Env -eq 'cursor') { '.cursor\commands' } else { '.claude\commands' }
        $cmdPath   = Join-Path $projectDir $cmdSubDir
        if (Test-Path $cmdPath) {
            Remove-Item -Recurse -Force $cmdPath
            Write-Success "Removed $cmdSubDir\"
        }
    }

    Write-Host ""
    Write-Success "Uninstall complete."
}

# ============================================================================
# Main
# ============================================================================

Write-Header
Confirm-Source

$targetEnv   = Select-Environment
$scope       = Select-Scope
$targetBase  = Resolve-TargetBase -Env $targetEnv -Scope $scope

Write-Step "Target environment: $targetEnv"
Write-Step "Installation scope: $scope"
Write-Step "Target base:        $targetBase"

if ($Uninstall) {
    Invoke-Uninstall -Env $targetEnv -Scope $scope
    exit 0
}

$components = Select-Components

Write-Host ""
$confirm = Read-Host "Proceed with installation? (y/n)"
if ($confirm -notmatch '^[Yy]') {
    Write-Warn "Installation cancelled."
    exit 0
}

if ($components.Skills)   { Install-Skills   -Env $targetEnv -Scope $scope -TargetBase $targetBase }
if ($components.Agents)   { Install-Agents   -Env $targetEnv -Scope $scope -TargetBase $targetBase }
if ($components.Commands) { Install-Commands -Env $targetEnv -Scope $scope -TargetBase $targetBase }
if ($components.AgentsMd) { Install-AgentsMd -Env $targetEnv -Scope $scope }

Write-Summary -Env $targetEnv -Scope $scope -Components $components
