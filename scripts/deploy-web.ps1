<#
Deploys build/web to Vercel production, then deletes every older MotoScan
deployment so only the live one is left.

  1. Build:   flutter build web --release --dart-define=...
  2. Deploy:  powershell -ExecutionPolicy Bypass -File scripts/deploy-web.ps1

Add -DryRun to list what would be deleted without deploying or deleting.
Old deployments are kept if the deploy fails or the site does not answer.
#>
param([switch]$DryRun)

$ErrorActionPreference = 'Stop'
$project = 'motoscan'
$site = 'https://motoscan-one.vercel.app'
$pattern = 'https://motoscan-[a-z0-9]+-bytebite\.vercel\.app'
$web = Join-Path $PSScriptRoot '..\build\web'

if (-not (Test-Path (Join-Path $web 'index.html'))) {
  throw "build\web\index.html not found. Run 'flutter build web' first."
}

# cmd /c keeps the CLI's progress messages on stderr from stopping the script.
function Invoke-Vercel([string]$arguments) {
  $text = cmd /c "vercel $arguments 2>&1" | Out-String
  if ($LASTEXITCODE -ne 0) { Write-Host $text; throw "vercel $arguments failed." }
  $text
}

function Get-Deployments {
  $list = Invoke-Vercel "ls $project"
  [regex]::Matches($list, $pattern) | ForEach-Object { $_.Value } | Select-Object -Unique
}

Push-Location $web
try {
  if ($DryRun) {
    $new = Get-Deployments | Select-Object -First 1
    Write-Host "Dry run. Live deployment: $new"
  } else {
    $out = Invoke-Vercel 'deploy --prod --yes'
    $new = [regex]::Match($out, $pattern).Value
    if (-not $new) {
      Write-Host $out
      throw 'No deployment address in the deploy output. Old deployments were kept.'
    }
    Write-Host "Deployed: $new"

    $status = (Invoke-WebRequest -Uri $site -Method Head -UseBasicParsing).StatusCode
    if ($status -ne 200) { throw "$site answered $status. Old deployments were kept." }
  }

  $all = @(Get-Deployments)
  if ($all -notcontains $new) { throw "$new is not in the deployment list. Old deployments were kept." }

  $old = @($all | Where-Object { $_ -ne $new } | ForEach-Object { $_ -replace '^https://', '' })
  if ($old.Count -eq 0) {
    Write-Host 'No older deployments to delete.'
  } elseif ($DryRun) {
    Write-Host "Would delete $($old.Count): $($old -join ', ')"
  } else {
    $confirm = ($old | ForEach-Object { "--confirm-name $_" }) -join ' '
    Invoke-Vercel "remove $($old -join ' ') $confirm --yes" | Out-Null
    Write-Host "Deleted $($old.Count) older deployment(s). Live: $new"
  }
} finally {
  Pop-Location
}
