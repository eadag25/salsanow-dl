# SalsaNOW repair: replaces whatever old SalsaNOW.exe is running with the latest build, in place.
$ErrorActionPreference = 'Continue'
$url = 'https://github.com/eadag25/salsanow-dl/releases/latest/download/SalsaNOW.exe'
# Old builds skip their update while this note exists; without it they fetch the current build.
Remove-Item 'I:\Apps\SalsaNOW\.salsanow_dl_tag' -Force -ErrorAction SilentlyContinue
$procs = Get-Process | Where-Object { ($_.ProcessName -like 'SalsaNOW*' -or $_.ProcessName -like 'ZNOW*') -and $_.ProcessName -ne 'SalsaNOWSettings' -and $_.Path }
$paths = @($procs | ForEach-Object { $_.Path } | Sort-Object -Unique)
$paths += 'I:\Apps\SalsaNOW\SalsaNOW.exe'
$paths = $paths | Sort-Object -Unique
Write-Host "Running / known SalsaNOW files:" -ForegroundColor Cyan
$paths | ForEach-Object { Write-Host "  $_" -ForegroundColor Yellow }
$tmp = Join-Path $env:TEMP 'SalsaNOW.latest.exe'
Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $tmp
if ((Get-Item $tmp).Length -lt 100000) { Write-Host 'Download failed.' -ForegroundColor Red; Read-Host 'Enter'; return }
foreach ($p in $paths) {
  try {
    $dir = Split-Path $p
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    if (Test-Path $p) { Rename-Item -Path $p -NewName ((Split-Path $p -Leaf) + '.old-' + [DateTime]::UtcNow.Ticks) -ErrorAction Stop }
    try { Copy-Item $tmp $p -Force -ErrorAction Stop }
    catch {
      $aside = Get-ChildItem "$p.old-*" | Sort-Object Name | Select-Object -Last 1
      if ($aside -and -not (Test-Path $p)) { Move-Item $aside.FullName $p }
      throw
    }
    Write-Host "  replaced: $p" -ForegroundColor Green
  } catch { Write-Host "  FAILED: $p -> $($_.Exception.Message)" -ForegroundColor Red }
}
$procs | ForEach-Object { try { $_.Kill() } catch {} }
Start-Sleep -Seconds 1
Start-Process -FilePath 'I:\Apps\SalsaNOW\SalsaNOW.exe' -WorkingDirectory 'I:\Apps\SalsaNOW'
Write-Host "Done. New SalsaNOW is starting. Send Claude a screenshot of this window." -ForegroundColor Cyan
Read-Host 'Enter to close'
