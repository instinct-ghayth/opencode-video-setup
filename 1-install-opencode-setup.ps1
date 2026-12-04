# OpenCode setup for Ghayth: same skills/plugins as Claude Code + HyperFrames
# Run in PowerShell (not as admin). Safe to re-run. Nothing is deleted.
# Switches:  -IncludeEcc   also add ECC (heavy, adds a lot of tokens per request)
#            -DryRun       only print what would happen
param([switch]$IncludeEcc, [switch]$DryRun)
$ErrorActionPreference = 'Continue'
function Step($t){ Write-Host "`n=== $t" -ForegroundColor Cyan }
function Run($cmd){ Write-Host "> $cmd" -ForegroundColor DarkGray; if(-not $DryRun){ Invoke-Expression $cmd } }

Step "1. Checks"
$nodeV = (& node -v) 2>$null
if(-not $nodeV){ Write-Host "Node.js is missing. HyperFrames needs Node 22+. Install the LTS from https://nodejs.org (about 30 MB), then re-run." -ForegroundColor Yellow; exit 1 }
$major = [int]($nodeV.TrimStart('v').Split('.')[0])
if($major -lt 22){ Write-Host "Node $nodeV is too old (need 22+). Update from https://nodejs.org, then re-run." -ForegroundColor Yellow; exit 1 }
Write-Host "Node $nodeV OK"
$ff = Get-Command ffmpeg -ErrorAction SilentlyContinue
if($ff){ Write-Host "FFmpeg OK" } else { Write-Host "FFmpeg NOT found. Needed to render. Get a small 'essentials' build from https://www.gyan.dev/ffmpeg/builds/ (about 30 MB zip), unzip, and add its bin folder to PATH. Skills will still install." -ForegroundColor Yellow }
$oc = Get-Command opencode -ErrorAction SilentlyContinue
if(-not $oc){ Write-Host "OpenCode not found in PATH. Open a new terminal or install it from https://opencode.ai/docs/ (standalone Windows binary), then re-run." -ForegroundColor Yellow; exit 1 }
$ocV = (& opencode --version) 2>$null
Write-Host "OpenCode version: $ocV"
# OpenCode 2.x uses "plugins"; 1.x uses "plugin"
$pluginKey = if("$ocV" -match '^\s*v?2\.'){ 'plugins' } else { 'plugin' }
Write-Host "Config key for plugins: $pluginKey"

Step "2. Back up and update OpenCode config"
$cfgDir = Join-Path $env:USERPROFILE ".config\opencode"
New-Item -ItemType Directory -Force -Path $cfgDir | Out-Null
$cfgPath = Join-Path $cfgDir "opencode.json"
if(Test-Path $cfgPath){ Copy-Item $cfgPath "$cfgPath.bak-$(Get-Date -Format yyyyMMdd-HHmm)"; $cfg = Get-Content $cfgPath -Raw | ConvertFrom-Json } else { $cfg = [pscustomobject]@{ '$schema' = 'https://opencode.ai/config.json' } }
if($cfg.PSObject.Properties.Name -contains 'plugin' -or $cfg.PSObject.Properties.Name -contains 'plugins'){ }
function AddToList($obj,$key,$val){
  $cur = @(); if($obj.PSObject.Properties.Name -contains $key){ $cur = @($obj.$key) }
  if($cur -notcontains $val){ $cur += $val }
  if($obj.PSObject.Properties.Name -contains $key){ $obj.$key = $cur } else { $obj | Add-Member -NotePropertyName $key -NotePropertyValue $cur }
}
# Superpowers (obra) - plugin registers all its skills by itself
AddToList $cfg $pluginKey 'superpowers@git+https://github.com/obra/superpowers.git'
# Playwright MCP (Microsoft)
if(-not ($cfg.PSObject.Properties.Name -contains 'mcp')){ $cfg | Add-Member -NotePropertyName mcp -NotePropertyValue ([pscustomobject]@{}) }
if(-not ($cfg.mcp.PSObject.Properties.Name -contains 'playwright')){
  $cfg.mcp | Add-Member -NotePropertyName playwright -NotePropertyValue ([pscustomobject]@{ type='local'; command=@('npx','@playwright/mcp@latest'); enabled=$true })
}
if($IncludeEcc){ AddToList $cfg $pluginKey 'ecc-universal' }
if($DryRun){ $cfg | ConvertTo-Json -Depth 10 } else { $cfg | ConvertTo-Json -Depth 10 | Set-Content -Encoding UTF8 $cfgPath; Write-Host "Wrote $cfgPath" }

Step "3. HyperFrames skills (core set only, small)"
# Installs to ~/.claude/skills, which OpenCode also reads
Run 'npx --yes hyperframes skills update'

Step "4. Matt Pocock skills"
Run 'npx --yes skills add mattpocock/skills -g -a opencode -y'

Step "5. Check HyperFrames environment"
Run 'npx --yes hyperframes doctor'

Write-Host "`nDone. Restart OpenCode, then ask: 'Using /hyperframes, make a 5 second test video'." -ForegroundColor Green
Write-Host "Not installed on purpose: Ponytail (no confirmed OpenCode support), ECC (heavy; re-run with -IncludeEcc if you want it), REA (never approved)." -ForegroundColor Yellow
