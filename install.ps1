# yor-skill installer (Windows, PowerShell 5.1 or newer)
#
# Without cloning:
#   irm https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.ps1 | iex
#   & ([scriptblock]::Create((irm https://raw.githubusercontent.com/dizzpy/yor-skill/main/install.ps1))) -Target opencode
#
# From a clone:
#   .\install.ps1                     copy skills to ~\.claude\skills (read by Claude Code AND OpenCode)
#   .\install.ps1 -Target opencode    copy to ~\.config\opencode\skills instead
#   .\install.ps1 -Target agents      copy to ~\.agents\skills instead
#   .\install.ps1 -Link               link instead of copy (for editing the skills; clone only)
#   .\install.ps1 -Ref v0.1.0         install a tag or branch (download mode; default main)
#   .\install.ps1 -Uninstall          remove the yor-* skills (keeps ~\.yor)
#
# It never edits your agent's settings files. Keep this file ASCII: PowerShell 5.1 misreads UTF-8 without a BOM.

param(
  [ValidateSet('claude', 'opencode', 'agents')] [string]$Target = 'claude',
  [switch]$Link,
  [string]$Ref = 'main',
  [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # the progress bar makes 5.1 downloads very slow

$repo = if ($env:YOR_REPO) { $env:YOR_REPO } else { 'dizzpy/yor-skill' }
$userHome = $env:USERPROFILE
$yorHome = if ($env:YOR_HOME) { $env:YOR_HOME } else { Join-Path $userHome '.yor' }
$skillsDir = Join-Path $userHome @{ claude = '.claude\skills'; opencode = '.config\opencode\skills'; agents = '.agents\skills' }[$Target]
$skills = 'yor-dev', 'yor-idea', 'yor-qa', 'yor-fix', 'yor-explain'

function Remove-Skill([string]$Path) {
  $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
  if (-not $item) { return $false }
  # A link: delete the link only. Remove-Item -Recurse in 5.1 can delete the files it points to.
  if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { [IO.Directory]::Delete($item.FullName) }
  else { Remove-Item -LiteralPath $item.FullName -Recurse -Force }
  return $true
}

if ($Uninstall) {
  foreach ($s in $skills) {
    $path = Join-Path $skillsDir $s
    if (Remove-Skill $path) { Write-Host "removed $path" }
  }
  Write-Host "Kept $yorHome (your profiles, reports and memory)."
  return
}

$tmp = $null
try {
  # Where are the files? Next to this script (clone), or download them.
  if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'skills\yor-dev\SKILL.md'))) {
    $repoDir = $PSScriptRoot
  } else {
    if ($Link) { throw '-Link needs a cloned repo.' }
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('yor-skill-' + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $tmp | Out-Null
    Write-Host "Downloading $repo@$Ref ..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -UseBasicParsing "https://codeload.github.com/$repo/zip/$Ref" -OutFile "$tmp\repo.zip"
    Expand-Archive -LiteralPath "$tmp\repo.zip" -DestinationPath "$tmp\repo"
    $repoDir = (Get-ChildItem "$tmp\repo" -Directory | Select-Object -First 1).FullName
    if (-not (Test-Path "$repoDir\skills\yor-dev\SKILL.md")) { throw 'Download did not contain the skills.' }
  }

  New-Item -ItemType Directory -Force -Path $skillsDir, (Join-Path $yorHome 'projects'), (Join-Path $yorHome 'guards') | Out-Null

  foreach ($s in $skills) {
    $src = Join-Path $repoDir "skills\$s"
    $dst = Join-Path $skillsDir $s
    Remove-Skill $dst | Out-Null
    if ($Link) { New-Item -ItemType Junction -Path $dst -Target $src | Out-Null }   # a junction needs no admin rights
    else { Copy-Item -LiteralPath $src -Destination $dst -Recurse }
    Write-Host "skill     -> $dst ($(if ($Link) { 'link' } else { 'copy' }))"
  }

  # Keep a copy of the guards next to your Yor data, so you can merge them later.
  Copy-Item -Path (Join-Path $repoDir 'guards\*') -Destination (Join-Path $yorHome 'guards') -Force
  Write-Host "guards    -> $yorHome\guards"
} finally {
  if ($tmp -and (Test-Path $tmp)) { Remove-Item -LiteralPath $tmp -Recurse -Force }
}

Write-Host @"

Done.

Next:
  1. Hard guards (recommended). Review, then merge one into your agent settings:
       Claude Code: $yorHome\guards\claude-code.settings.json  -> $userHome\.claude\settings.json
       OpenCode:    $yorHome\guards\opencode.permissions.json  -> $userHome\.config\opencode\opencode.json
  2. Optional, Claude Code only, needs Node.js: shorten long passing test output.
     Merge $yorHome\guards\claude-code.output-filter.json into $userHome\.claude\settings.json
  3. Open a project and run /yor-dev <story-id> --plan-only (or /yor-idea "<your idea>"
     --plan-only when there is no story). The first run creates
     $yorHome\projects\<slug>\project.yaml by asking you a few questions.
"@
