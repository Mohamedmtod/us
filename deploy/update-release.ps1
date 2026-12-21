<#
.SYNOPSIS
  Publishes a new Between Us Android APK to the private Cloudflare R2 bucket and redeploys the password-protected Cloudflare Pages portal.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\deploy\update-release.ps1
#>
param(
  [string]$ApkPath = "build/app/outputs/flutter-apk/app-release.apk",
  [string]$Version = "",
  [string]$BucketName = "between-us-releases",
  [string]$ObjectKey = "downloads/between-us.apk",
  [string]$PagesProject = "between-us-mt",
  [string]$PortalUrl = "https://between-us-mt.pages.dev"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ApkPath)) {
  throw "APK not found at '$ApkPath'. Run 'flutter build apk --release' first."
}

if ([string]::IsNullOrWhiteSpace($Version)) {
  $pubspecLine = Select-String -Path "pubspec.yaml" -Pattern '^version:\s*(.+)$' | Select-Object -First 1
  if (-not $pubspecLine) {
    throw "Could not read version from pubspec.yaml. Pass -Version explicitly."
  }
  $Version = $pubspecLine.Matches[0].Groups[1].Value.Trim()
}

$versionParts = $Version -split '\+'
$versionDisplay = if ($versionParts.Count -eq 2) {
  "$($versionParts[0]) (Build $($versionParts[1]))"
} else {
  $Version
}

$apkFile = Get-Item $ApkPath
$sizeBytes = $apkFile.Length
$sizeDisplay = "{0:N1} MB" -f ($sizeBytes / 1MB)
$sha256 = (Get-FileHash $apkFile.FullName -Algorithm SHA256).Hash

$now = Get-Date
$releaseDateIso = $now.ToString("yyyy-MM-dd")
$releaseDateEn = $now.ToString("MMMM d, yyyy", [System.Globalization.CultureInfo]::InvariantCulture)
$arCulture = [System.Globalization.CultureInfo]::GetCultureInfo("ar-EG")
$releaseDateAr = $now.ToString("d MMMM yyyy", $arCulture)

Write-Host "Publishing Between Us $versionDisplay ($sizeDisplay, SHA-256: $sha256)..." -ForegroundColor Cyan

# 1. Upload APK to the private R2 bucket under the same object key with no-cache headers
npx --yes wrangler r2 object put "$BucketName/$ObjectKey" `
  --file="$($apkFile.FullName)" `
  --remote `
  --content-type="application/vnd.android.package-archive" `
  --cache-control="no-cache, no-store, must-revalidate" `
  --content-disposition='attachment; filename="between-us.apk"'

if ($LASTEXITCODE -ne 0) {
  throw "Wrangler R2 upload failed."
}

# 2. Update private release metadata (UTF-8 without BOM for esbuild JSON import)
$releaseMetaPath = Join-Path (Get-Location) "deploy/cloudflare-pages/lib/release-meta.json"
$payload = [ordered]@{
  appName = "Between Us"
  appNameAr = "بيننا"
  version = $Version
  versionDisplay = $versionDisplay
  sizeBytes = $sizeBytes
  sizeDisplay = $sizeDisplay
  releaseDateIso = $releaseDateIso
  releaseDateEn = $releaseDateEn
  releaseDateAr = $releaseDateAr
  sha256 = $sha256
  objectKey = $ObjectKey
}
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($releaseMetaPath, ($payload | ConvertTo-Json -Depth 4) + "`n", $utf8NoBom)

# 3. Redeploy Cloudflare Pages (with Functions + private R2 binding)
Push-Location "deploy/cloudflare-pages"
try {
  npx --yes wrangler pages deploy public --project-name=$PagesProject --branch=main --commit-dirty=true
  if ($LASTEXITCODE -ne 0) {
    throw "Wrangler Pages deploy failed."
  }
} finally {
  Pop-Location
}

# 4. Verify portal health endpoint
Write-Host "Verifying live portal health..." -ForegroundColor Cyan
$sessionRes = Invoke-WebRequest -Uri "$PortalUrl/api/session" -UseBasicParsing
Write-Host "HTTP $($sessionRes.StatusCode) | $($sessionRes.Content)" -ForegroundColor Green
Write-Host "Note: Public r2.dev access is disabled for security. Verify authenticated download by signing in at $PortalUrl." -ForegroundColor Yellow
Write-Host "Done! Permanent portal URL: $PortalUrl" -ForegroundColor Green
