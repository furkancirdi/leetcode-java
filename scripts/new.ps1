# Creates a folder for a new LeetCode problem with a Java template.
# Usage: .\new.cmd two-sum
#        .\new.cmd https://leetcode.com/problems/two-sum/description/
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Problem
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)

# Accept a full URL or a bare slug
$slug = $Problem.Trim()
if ($slug -match 'problems/([^/?#]+)') { $slug = $Matches[1] }
$slug = $slug.Trim('/').ToLower()

$body = @{
    query     = 'query q($titleSlug: String!) { question(titleSlug: $titleSlug) { questionFrontendId title titleSlug difficulty topicTags { name } } }'
    variables = @{ titleSlug = $slug }
} | ConvertTo-Json -Depth 5

$q = (Invoke-RestMethod -Uri 'https://leetcode.com/graphql' -Method Post -ContentType 'application/json' `
        -Body $body -Headers @{ Referer = 'https://leetcode.com' }).data.question
if (-not $q) { throw "Problem not found on LeetCode: '$slug'" }

$id = '{0:D4}' -f [int]$q.questionFrontendId
$folder = Join-Path $root "problems\$id-$($q.titleSlug)"
$tags = ($q.topicTags | ForEach-Object { $_.name }) -join ', '
$link = "https://leetcode.com/problems/$($q.titleSlug)/"

if (Test-Path $folder) {
    Write-Host "Already exists: $folder" -ForegroundColor Yellow
    exit 0
}
New-Item -ItemType Directory -Path $folder | Out-Null

$readme = @"
# $($q.questionFrontendId). $($q.title)

**Difficulty:** $($q.difficulty)
**Topics:** $tags
**Link:** $link

## Approach

<!-- Write your approach here -->

## Complexity

- Time: O(?)
- Space: O(?)
"@

$java = @"
// $($q.questionFrontendId). $($q.title)
// $link

class Solution {

}
"@

[IO.File]::WriteAllText((Join-Path $folder 'README.md'), $readme + "`n", $utf8)
[IO.File]::WriteAllText((Join-Path $folder 'Solution.java'), $java + "`n", $utf8)

Write-Host "Created $id. $($q.title) [$($q.difficulty)]" -ForegroundColor Green
Write-Host "  $folder\Solution.java"
