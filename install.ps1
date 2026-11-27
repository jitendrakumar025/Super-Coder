# Super Coder — one-command skill installer for Claude Code and Codex (Windows / PowerShell)
#   irm https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.ps1 | iex
#
# Safe to re-run. A failed step never stops the rest; failures are listed at the end.

$ErrorActionPreference = "Continue"
$Installed = New-Object System.Collections.Generic.List[string]
$Failed    = New-Object System.Collections.Generic.List[string]

function Say($m)  { Write-Host "==> $m" -ForegroundColor Cyan }
function Ok($m)   { Write-Host "  [ok] $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  [!]  $m" -ForegroundColor Yellow }
function Have($c) { return [bool](Get-Command $c -ErrorAction SilentlyContinue) }

# Try "label" { scriptblock }  -> records pass/fail, never aborts
function Try-Step($label, [scriptblock]$block) {
  try {
    $global:LASTEXITCODE = 0
    $out = & $block 2>&1 | Out-String
    if ($LASTEXITCODE -ne 0) { throw $out }
    Ok $label; $Installed.Add($label)
  } catch {
    Write-Host "  [x]  $label" -ForegroundColor Red
    ($_.ToString().Trim() -split "`n" | Select-Object -Last 5) | ForEach-Object { Write-Host "       $_" }
    $Failed.Add($label)
  }
}

# ---------- detect agents ----------
$HasClaude = Have "claude"
$HasCodex  = (Have "codex") -or (Test-Path "$HOME\.codex")

if (-not $HasClaude -and -not $HasCodex) {
  Write-Host "Neither Claude Code (claude) nor Codex (codex) was found on PATH." -ForegroundColor Red
  Write-Host "Install one of them first, then re-run this script."
  return
}
if (-not (Have "npx")) { Write-Host "Node.js (npx) is required. Install Node 18+ and re-run." -ForegroundColor Red; return }
if (-not (Have "git")) { Write-Host "git is required. Install Git for Windows and re-run." -ForegroundColor Red; return }

Say "Super Coder installer"
if ($HasClaude) { Ok "Claude Code detected" } else { Warn "Claude Code not found - skipping Claude-only steps" }
if ($HasCodex)  { Ok "Codex detected" }       else { Warn "Codex not found - skipping Codex-only steps" }

$Agents = @()
if ($HasClaude) { $Agents += @("-a", "claude-code") }
if ($HasCodex)  { $Agents += @("-a", "codex") }

function Skills-Add([string]$repo, [string[]]$extra = @()) {
  & npx -y skills@latest add $repo @extra @Agents -g -y
}

# ---------- 1. Skills installed for every detected agent ----------
Say "Installing skills (global, all detected agents)"
Try-Step "Grill Me + Handoff"          { Skills-Add "mattpocock/skills" @("--skill","grill-me","--skill","handoff") }
Try-Step "Frontend Design"             { Skills-Add "anthropics/skills" @("--skill","frontend-design") }
Try-Step "Vercel React Best Practices" { Skills-Add "vercel-labs/agent-skills" @("--skill","react-best-practices") }
Try-Step "Trail of Bits Security"      { Skills-Add "trailofbits/skills" }
Try-Step "Karpathy Guidelines"         { Skills-Add "multica-ai/andrej-karpathy-skills" }
Try-Step "Caveman + Compress"          { Skills-Add "JuliusBrussee/caveman" }

# ---------- 2. Superpowers ----------
Say "Superpowers"
if ($HasClaude) {
  Try-Step "Superpowers (Claude marketplace)" { & claude plugin marketplace add obra/superpowers-marketplace }
  Try-Step "Superpowers (Claude plugin)"      { & claude plugin install superpowers@superpowers-marketplace }
}
if ($HasCodex) {
  $SpDir  = "$HOME\.codex\superpowers"
  $Skills = "$HOME\.agents\skills"
  New-Item -ItemType Directory -Force -Path "$HOME\.codex", $Skills | Out-Null
  if (Test-Path "$SpDir\.git") {
    Try-Step "Superpowers (Codex update)" { & git -C $SpDir pull --ff-only }
  } else {
    Try-Step "Superpowers (Codex clone)"  { & git clone --depth 1 https://github.com/obra/superpowers.git $SpDir }
  }
  # Junction needs no admin rights or Developer Mode (unlike symlinks)
  Try-Step "Superpowers (Codex link)" {
    if (Test-Path "$Skills\superpowers") { Remove-Item "$Skills\superpowers" -Force -Recurse }
    New-Item -ItemType Junction -Path "$Skills\superpowers" -Target "$SpDir\skills" | Out-Null
  }
}

# ---------- 3. Context Mode ----------
Say "Context Mode"
if ($HasClaude) {
  Try-Step "Context Mode (Claude marketplace)" { & claude plugin marketplace add mksglu/context-mode }
  Try-Step "Context Mode (Claude plugin)"      { & claude plugin install context-mode@context-mode }
}
if ($HasCodex) { Warn "Context Mode: Codex setup is manual - see https://github.com/mksglu/context-mode" }

# ---------- 4. RTK (Rust Token Killer) ----------
Say "RTK"
if (-not (Have "rtk")) {
  if (Have "cargo") {
    Try-Step "RTK binary (cargo)" { & cargo install --git https://github.com/rtk-ai/rtk }
  } else {
    Warn "RTK needs Rust's cargo on Windows. Install from https://rustup.rs and re-run,"
    Warn "or download a release binary: https://github.com/rtk-ai/rtk/releases"
  }
} else { Ok "RTK already installed" }
if (Have "rtk") {
  if ($HasClaude) { Try-Step "RTK hook (Claude Code)" { & rtk init -g } }
  if ($HasCodex)  { Try-Step "RTK hook (Codex)"       { & rtk init -g --codex } }
}

# ---------- summary ----------
Write-Host ""
Say "Done"
Write-Host "  $($Installed.Count) succeeded, $($Failed.Count) failed"
if ($Failed.Count -gt 0) {
  Write-Host "  Failed steps:"; $Failed | ForEach-Object { Write-Host "    - $_" }
  Write-Host "  Re-run the script, or install those manually (see README)."
}
Write-Host "  Restart Claude Code / Codex to load everything."
