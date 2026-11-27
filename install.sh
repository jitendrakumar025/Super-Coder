#!/usr/bin/env bash
# Super Coder — one-command skill installer for Claude Code and Codex.
#   curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.sh | bash
#
# Safe to re-run. A failed step never stops the rest; failures are listed at the end.

set -uo pipefail

# ---------- tiny UI helpers ----------
B=$'\033[1m'; G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; D=$'\033[2m'; N=$'\033[0m'
say()  { printf "%s==>%s %s\n" "$B" "$N" "$*"; }
ok()   { printf "  %s✓%s %s\n" "$G" "$N" "$*"; }
warn() { printf "  %s!%s %s\n" "$Y" "$N" "$*"; }
FAILED=(); INSTALLED=()
have() { command -v "$1" >/dev/null 2>&1; }

# try "label" cmd args...   -> runs, records pass/fail, never aborts the script
try() {
  local label="$1"; shift
  if "$@" >/tmp/super-coder.log 2>&1; then
    ok "$label"; INSTALLED+=("$label")
  else
    printf "  %s✗%s %s %s(see below)%s\n" "$R" "$N" "$label" "$D" "$N"
    sed 's/^/      /' /tmp/super-coder.log | tail -n 5
    FAILED+=("$label")
  fi
}

# ---------- detect agents ----------
HAS_CLAUDE=0; HAS_CODEX=0
have claude && HAS_CLAUDE=1
{ have codex || [ -d "$HOME/.codex" ]; } && HAS_CODEX=1

if [ $HAS_CLAUDE -eq 0 ] && [ $HAS_CODEX -eq 0 ]; then
  echo "${R}Neither Claude Code (claude) nor Codex (codex) was found on PATH.${N}"
  echo "Install one of them first, then re-run this script."
  exit 1
fi

say "Super Coder installer"
[ $HAS_CLAUDE -eq 1 ] && ok "Claude Code detected" || warn "Claude Code not found — skipping Claude-only steps"
[ $HAS_CODEX  -eq 1 ] && ok "Codex detected"       || warn "Codex not found — skipping Codex-only steps"

have npx || { echo "${R}Node.js (npx) is required.${N} Install Node 18+ and re-run."; exit 1; }
have git || { echo "${R}git is required.${N}"; exit 1; }

# Agent flags for the universal `skills` CLI (https://github.com/vercel-labs/skills)
AGENTS=()
[ $HAS_CLAUDE -eq 1 ] && AGENTS+=(-a claude-code)
[ $HAS_CODEX  -eq 1 ] && AGENTS+=(-a codex)

# skills_add <repo> [--skill name ...]
skills_add() {
  local repo="$1"; shift
  npx -y skills@latest add "$repo" "$@" "${AGENTS[@]}" -g -y
}

# ---------- 1. Skills installed for every detected agent ----------
say "Installing skills (global, all detected agents)"

# Grill Me + Handoff — mattpocock/skills (skills/productivity/grill-me, skills/productivity/handoff)
try "Grill Me + Handoff"        skills_add mattpocock/skills --skill grill-me --skill handoff

# Frontend Design — Anthropic official
try "Frontend Design"           skills_add anthropics/skills --skill frontend-design

# Vercel React Best Practices
try "Vercel React Best Practices" skills_add vercel-labs/agent-skills --skill react-best-practices

# Trail of Bits security skills (whole repo)
try "Trail of Bits Security"    skills_add trailofbits/skills

# Karpathy Guidelines
try "Karpathy Guidelines"       skills_add multica-ai/andrej-karpathy-skills

# Caveman (+ Caveman Compress)
try "Caveman + Compress"        skills_add JuliusBrussee/caveman

# ---------- 2. Superpowers ----------
say "Superpowers"
if [ $HAS_CLAUDE -eq 1 ]; then
  try "Superpowers (Claude marketplace)" claude plugin marketplace add obra/superpowers-marketplace
  try "Superpowers (Claude plugin)"      claude plugin install superpowers@superpowers-marketplace
fi
if [ $HAS_CODEX -eq 1 ]; then
  SP_DIR="$HOME/.codex/superpowers"
  mkdir -p "$HOME/.codex" "$HOME/.agents/skills"
  if [ -d "$SP_DIR/.git" ]; then
    try "Superpowers (Codex update)" git -C "$SP_DIR" pull --ff-only
  else
    try "Superpowers (Codex clone)"  git clone --depth 1 https://github.com/obra/superpowers.git "$SP_DIR"
  fi
  try "Superpowers (Codex link)" ln -sfn "$SP_DIR/skills" "$HOME/.agents/skills/superpowers"
fi

# ---------- 3. Context Mode ----------
say "Context Mode"
if [ $HAS_CLAUDE -eq 1 ]; then
  try "Context Mode (Claude marketplace)" claude plugin marketplace add mksglu/context-mode
  try "Context Mode (Claude plugin)"      claude plugin install context-mode@context-mode
fi
if [ $HAS_CODEX -eq 1 ]; then
  warn "Context Mode: Codex setup is manual — see https://github.com/mksglu/context-mode"
fi

# ---------- 4. RTK (Rust Token Killer) ----------
say "RTK"
if ! have rtk; then
  if have brew; then
    try "RTK binary (brew)" brew install rtk
  elif have cargo; then
    try "RTK binary (cargo)" cargo install --git https://github.com/rtk-ai/rtk
  else
    try "RTK binary (install script)" bash -c \
      'curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh'
  fi
else
  ok "RTK already installed"
fi
if have rtk; then
  [ $HAS_CLAUDE -eq 1 ] && try "RTK hook (Claude Code)" rtk init -g
  [ $HAS_CODEX  -eq 1 ] && try "RTK hook (Codex)"       rtk init -g --codex
fi

# ---------- summary ----------
echo
say "Done"
printf "  %s%d succeeded%s, %s%d failed%s\n" "$G" "${#INSTALLED[@]}" "$N" "$R" "${#FAILED[@]}" "$N"
if [ ${#FAILED[@]} -gt 0 ]; then
  echo "  Failed steps:"; printf "    - %s\n" "${FAILED[@]}"
  echo "  Re-run the script, or install those manually (see README)."
fi
echo "  Restart Claude Code / Codex to load everything."
