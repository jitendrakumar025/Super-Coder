# ⚡ Super Coder

**One command to turn Claude Code and Codex into a much better coding partner.**

Super Coder installs a hand-picked stack of the best agent skills, plugins and token-savers, for whichever of **Claude Code** and **Codex** you have installed. Nothing is installed for a tool you don't use.

**macOS / Linux / WSL**
```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.sh | bash
```

**Windows (PowerShell)**
```powershell
irm https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.ps1 | iex
```

Safe to re-run. If one step fails, the rest still install and you get a summary at the end.

---

## What you get

### 🧠 Think first
| Skill | What it does | Claude Code | Codex |
|---|---|:-:|:-:|
| [**Superpowers**](https://github.com/obra/superpowers) | Full dev workflow: brainstorm, plan, TDD, review | ✅ plugin | ✅ skills |
| [**Grill Me**](https://github.com/mattpocock/skills/tree/main/skills/productivity/grill-me) | The agent interrogates your idea before writing code | ✅ | ✅ |
| [**Karpathy Guidelines**](https://github.com/multica-ai/andrej-karpathy-skills) | Simple, surgical, goal-driven coding behavior | ✅ | ✅ |

### 🚀 Ship better
| Skill | What it does | Claude Code | Codex |
|---|---|:-:|:-:|
| [**Frontend Design**](https://github.com/anthropics/skills/tree/main/skills/frontend-design) | Distinctive UI that doesn't look like template output | ✅ | ✅ |
| [**Vercel React Best Practices**](https://github.com/vercel-labs/agent-skills/tree/main/skills/react-best-practices) | Performance rules for React and Next.js | ✅ | ✅ |
| [**Trail of Bits Security**](https://github.com/trailofbits/skills) | Security review, auditing and static analysis skills | ✅ | ✅ |

### 💸 Spend less
| Skill | What it does | Claude Code | Codex |
|---|---|:-:|:-:|
| [**Handoff**](https://github.com/mattpocock/skills/tree/main/skills/productivity/handoff) | Clean session handoff summaries for the next agent | ✅ | ✅ |
| [**Context Mode**](https://github.com/mksglu/context-mode) | Keeps bulky tool output out of your context window | ✅ plugin | ⚠️ manual |
| [**Caveman + Compress**](https://github.com/JuliusBrussee/caveman) | Terse output and compressed memory files to save tokens | ✅ | ✅ |
| [**RTK (Rust Token Killer)**](https://github.com/rtk-ai/rtk) | CLI proxy that trims command output before the model sees it | ✅ hook | ✅ hook |

---

## Requirements

- **Node.js 18+** (for `npx`)
- **git**
- At least one of: [Claude Code](https://docs.claude.com/en/docs/claude-code) or [Codex](https://github.com/openai/codex)
- **RTK binary:** `brew` (macOS/Linux), `cargo` (any OS), or the install script (macOS/Linux/WSL). On native Windows, RTK needs [Rust/cargo](https://rustup.rs) or a [release binary](https://github.com/rtk-ai/rtk/releases).

| OS | Script | Shell |
|---|---|---|
| macOS | `install.sh` | Terminal (zsh/bash) |
| Linux | `install.sh` | bash |
| Windows (native) | `install.ps1` | PowerShell 5.1+ or 7 |
| Windows (WSL) | `install.sh` | Run inside the WSL distro |

## Install

### macOS

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.sh | bash
```

### Linux

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.sh | bash
```

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.ps1 | iex
```

If scripts are blocked, run PowerShell once with:
```powershell
powershell -ExecutionPolicy Bypass -Command "irm https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.ps1 | iex"
```

> **Using WSL?** Use the macOS/Linux command inside your WSL terminal. Tools installed in WSL are separate from Windows-side Claude Code/Codex.

### Prefer to read the script first?

```bash
# macOS / Linux / WSL
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.sh -o install.sh
less install.sh && bash install.sh
```
```powershell
# Windows
irm https://raw.githubusercontent.com/YOUR_USERNAME/super-coder/main/install.ps1 -OutFile install.ps1
notepad install.ps1; .\install.ps1
```

Restart Claude Code / Codex afterward.

## How it works

1. **Detects** `claude` and `codex` on your machine.
2. **Skills:** uses the [`skills`](https://github.com/vercel-labs/skills) CLI to install global skills into every detected agent.
3. **Claude plugins:** Superpowers and Context Mode are installed through `claude plugin`, so you get their hooks and commands.
4. **Codex:** Superpowers is cloned to `~/.codex/superpowers` and linked into `~/.agents/skills/` (a symlink on macOS/Linux, a junction on Windows, so no admin rights are needed).
5. **RTK:** installs the binary, then runs `rtk init -g` (and `--codex` for Codex) to register its hooks.

The script only touches user-level config. It never edits your projects.

## Updating

Re-run the install command. Skills and the Superpowers clone update in place.

## Uninstall

```bash
# Skills installed via the skills CLI
npx skills remove            # pick the ones to remove

# Claude plugins
claude plugin uninstall superpowers@superpowers-marketplace
claude plugin uninstall context-mode@context-mode

# Codex Superpowers (macOS/Linux)
rm -rf ~/.codex/superpowers ~/.agents/skills/superpowers
# Codex Superpowers (Windows PowerShell)
# Remove-Item -Recurse -Force $HOME\.codex\superpowers, $HOME\.agents\skills\superpowers

# RTK
rtk init -g --uninstall   # then remove the binary with brew/cargo
```

## Troubleshooting

- **A step shows ✗:** its last few log lines print inline. Re-run once, then install that tool manually from its own repo (linked above).
- **`npx: command not found`:** install Node.js 18+.
- **Context Mode on Codex:** setup is manual. Follow the Context Mode repo's instructions.
- **Skills don't appear:** fully restart the agent. Skills load at session start.

## Customize

Fork this repo and edit `install.sh` and `install.ps1`. Each tool is one clearly labeled block, so adding or removing one is a one-line change.

## Credits

All the real work belongs to the original authors: [obra](https://github.com/obra), [Matt Pocock](https://github.com/mattpocock), [multica-ai](https://github.com/multica-ai), [Anthropic](https://github.com/anthropics/skills), [Vercel Labs](https://github.com/vercel-labs), [Trail of Bits](https://github.com/trailofbits), [mksglu](https://github.com/mksglu), [Julius Brussee](https://github.com/JuliusBrussee) and [rtk-ai](https://github.com/rtk-ai). Super Coder is only a convenience installer. Please star and support their repos.

## License

MIT for this installer. Each included skill keeps its own license.
