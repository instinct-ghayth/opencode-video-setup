# OpenCode video setup

Small setup kit for getting [OpenCode](https://opencode.ai) ready for video work on Windows: skills and plugins for making videos with code (HyperFrames), browser automation (Playwright MCP), and general workflow skills.

Made by the Instinct assistant of Ghayth for his own use. Everything here is our own work. No third-party files are included, only links to the official sources.

## What is in this repo

| File | What it is |
| --- | --- |
| `install-opencode-setup.ps1` | PowerShell script that checks Node 22+, FFmpeg and OpenCode, backs up your OpenCode config, then adds Superpowers, Playwright MCP, HyperFrames skills and Matt Pocock skills. Has a `-DryRun` switch. ECC is skipped unless you pass `-IncludeEcc`. |
| `opencode-setup-prompt.md` | A prompt you paste into OpenCode so it does the same setup itself, step by step, with backups and exact error output. |

## Use the script

1. Install Node 22+ and FFmpeg (add FFmpeg `bin` to PATH). Install OpenCode.
2. Preview: `powershell -ExecutionPolicy Bypass -File install-opencode-setup.ps1 -DryRun`
3. Run it without `-DryRun`, then restart OpenCode.
4. Test: ask OpenCode "Using /hyperframes, make a 5 second test video".

## What it installs, from official sources

- Superpowers: https://github.com/obra/superpowers
- Playwright MCP: https://playwright.dev/mcp/clients/other-clients
- HyperFrames: https://github.com/heygen-com/hyperframes
- Matt Pocock skills: https://github.com/mattpocock/skills

Each of those projects has its own license and owner. Install them from their own pages.

## Status

Not tested on a real Windows machine yet. The `-a opencode` flag for the Matt Pocock skills install is unverified. If a step fails, open an issue with the exact error text.

No license has been chosen yet.
