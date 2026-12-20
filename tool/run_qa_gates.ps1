$ErrorActionPreference = "Continue"
$root = (Get-Location).Path
$tmpDir = Join-Path $root "build\.tmp"
$reportDir = Join-Path $root "build\qa-reports"
New-Item -ItemType Directory -Force -Path $tmpDir | Out-Null
New-Item -ItemType Directory -Force -Path $reportDir | Out-Null
$env:TEMP = $tmpDir
$env:TMP = $tmpDir

$results = @()

function Run-Gate($name, [scriptblock]$action) {
  Write-Host "`n=== $name ===" -ForegroundColor Cyan
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  $global:LASTEXITCODE = 0
  & $action
  $code = $LASTEXITCODE
  $sw.Stop()
  $secs = [math]::Round($sw.Elapsed.TotalSeconds, 1)
  $status = if ($code -eq 0) { "PASS" } else { "FAIL ($code)" }
  Write-Host "--> $name : $status (${secs}s)" -ForegroundColor $(if ($code -eq 0) { "Green" } else { "Red" })
  $script:results += [PSCustomObject]@{
    Gate = $name
    Status = $status
    Seconds = $secs
    ExitCode = $code
  }
}

# Gate 0: Static Analysis
Run-Gate "Static Analysis (flutter analyze)" {
  flutter analyze --no-pub
}

# Gate 1: Unit Core, SQL/Edge Guards, Privacy & Widget Edge Cases
$bucket1 = Get-ChildItem -Path "test\unit" -Filter "*.dart" | ForEach-Object { $_.FullName }
Run-Gate "Bucket 1 — Unit Core & Guards" {
  flutter test --no-pub --reporter compact $bucket1
}

# Gate 2: Unit Domain & Tooling
Run-Gate "Bucket 2 — Unit Domain & Tool" {
  flutter test --no-pub --reporter compact test\unit\domain test\unit\tool
}

# Gate 3: Widget Core (day4–day11 + root widget_test)
$bucket3 = @("test\widget_test.dart") + (
  Get-ChildItem -Path "test\widget" -Filter "*.dart" |
    Where-Object { $_.Name -match '^day(4|6|7|8|9|10|11)_' } |
    ForEach-Object { $_.FullName }
)
Run-Gate "Bucket 3 — Widget Core" {
  flutter test --no-pub --reporter compact $bucket3
}

# Gate 4: Widget Screens, All 11 Themes & QA Routing
$bucket4 = Get-ChildItem -Path "test\widget" -Filter "*.dart" |
  Where-Object { $_.Name -notmatch '^day(4|6|7|8|9|10|11)_' } |
  ForEach-Object { $_.FullName }
Run-Gate "Bucket 4 — Widget Screens & QA" {
  flutter test --no-pub --reporter compact $bucket4
}

# Write summary report
$lines = @(
  "# QA Gates Summary (Zero-Docker)",
  "",
  "Run at: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
  "",
  "| Gate | Status | Duration (s) |",
  "|---|---|---|"
)
foreach ($r in $results) {
  $lines += "| $($r.Gate) | $($r.Status) | $($r.Seconds) |"
}
$lines -join "`n" | Set-Content -Path (Join-Path $reportDir "summary.md") -Encoding UTF8

$failed = @($results | Where-Object { $_.ExitCode -ne 0 }).Count
Write-Host "`nSummary written to build\qa-reports\summary.md"
if ($failed -gt 0) {
  Write-Host "QA GATES FAILED: $failed gate(s) failed." -ForegroundColor Red
  exit 1
}
Write-Host "ALL QA GATES PASSED." -ForegroundColor Green
exit 0
