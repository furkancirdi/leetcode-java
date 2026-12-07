# Updates the main README table, commits the solved problem(s) and pushes.
# Usage: .\done.cmd            -> commits every changed problem folder
#        .\done.cmd two-sum    -> commits only that problem (slug or number)
param(
    [Parameter(Position = 0)]
    [string]$Problem
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
Set-Location $root

function Get-ProblemInfo($dir) {
    $readme = Join-Path $dir.FullName 'README.md'
    if (-not (Test-Path $readme)) { return $null }
    $text = [IO.File]::ReadAllText($readme)
    $info = [ordered]@{ Folder = $dir.Name; Number = 0; Title = $dir.Name; Difficulty = ''; Topics = '' }
    if ($text -match '(?m)^#\s*(\d+)\.\s*(.+?)\s*$') { $info.Number = [int]$Matches[1]; $info.Title = $Matches[2] }
    if ($text -match '(?m)^\*\*Difficulty:\*\*\s*(.+?)\s*$') { $info.Difficulty = $Matches[1] }
    if ($text -match '(?m)^\*\*Topics:\*\*\s*(.*?)\s*$') { $info.Topics = $Matches[1] }
    [pscustomobject]$info
}

# ---- Read all problem folders ----
$problems = Get-ChildItem (Join-Path $root 'problems') -Directory -ErrorAction SilentlyContinue |
    ForEach-Object { Get-ProblemInfo $_ } | Where-Object { $_ } | Sort-Object Number

# ---- Pick which problem folders to commit ----
if ($Problem) {
    $key = $Problem.Trim()
    if ($key -match 'problems/([^/?#]+)') { $key = $Matches[1] }
    $key = $key.Trim('/').ToLower()
    $targets = @($problems | Where-Object {
        $_.Folder -eq $key -or $_.Folder -like "*-$key" -or ($key -match '^\d+$' -and $_.Number -eq [int]$key)
    })
    if ($targets.Count -eq 0) { throw "No problem folder matches '$Problem'" }
} else {
    $changed = git status --porcelain -- problems | ForEach-Object {
        if ($_ -match 'problems/([^/]+)') { $Matches[1] }
    } | Sort-Object -Unique
    $targets = @($problems | Where-Object { $changed -contains $_.Folder })
    if ($targets.Count -eq 0) { Write-Host 'Nothing to commit.' -ForegroundColor Yellow; exit 0 }
}

# ---- Rebuild the table in the main README ----
# Only list problems already committed or being committed now
$tracked = git ls-files -- problems | ForEach-Object { if ($_ -match '^problems/([^/]+)/') { $Matches[1] } } | Sort-Object -Unique
$targetFolders = $targets | ForEach-Object { $_.Folder }
$listed = @($problems | Where-Object { $tracked -contains $_.Folder -or $targetFolders -contains $_.Folder })

$easy = @($listed | Where-Object Difficulty -eq 'Easy').Count
$medium = @($listed | Where-Object Difficulty -eq 'Medium').Count
$hard = @($listed | Where-Object Difficulty -eq 'Hard').Count

$rows = foreach ($p in $listed) {
    "| $($p.Number) | [$($p.Title)](problems/$($p.Folder)/) | [Java](problems/$($p.Folder)/Solution.java) | $($p.Difficulty) | $($p.Topics) |"
}
$table = @(
    "**Solved:** $($listed.Count) (Easy: $easy, Medium: $medium, Hard: $hard)"
    ''
    '| # | Title | Solution | Difficulty | Topics |'
    '|---:|---|---|---|---|'
) + $rows

$mainReadme = Join-Path $root 'README.md'
$content = [IO.File]::ReadAllText($mainReadme)
$pattern = '(?s)(<!-- PROBLEMS:START -->).*?(<!-- PROBLEMS:END -->)'
$content = [regex]::Replace($content, $pattern, { param($m) $m.Groups[1].Value + "`n" + ($table -join "`n") + "`n" + $m.Groups[2].Value })
[IO.File]::WriteAllText($mainReadme, $content, $utf8)

foreach ($t in $targets) { git add -- "problems/$($t.Folder)" }
git add -- README.md

if ($targets.Count -eq 1) {
    $t = $targets[0]
    $ErrorActionPreference = 'Continue'
    $isNew = -not (git log --oneline -1 -- "problems/$($t.Folder)" 2>&1 | Where-Object { $_ -is [string] })
    $ErrorActionPreference = 'Stop'
    $verb = if ($isNew) { 'Add' } else { 'Update' }
    $msg = "$verb $($t.Number). $($t.Title) ($($t.Difficulty))"
} else {
    $msg = "Add/update $($targets.Count) problems: " + (($targets | ForEach-Object { $_.Number }) -join ', ')
}

git commit -m $msg
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if (git remote) {
    git push
} else {
    Write-Host 'No GitHub remote yet; committed locally only.' -ForegroundColor Yellow
}
