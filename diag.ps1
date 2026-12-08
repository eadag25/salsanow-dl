# SalsaNOW start-chain diagnosis (read-only, plus a persistence marker on I:\)
$out = New-Object System.Collections.Generic.List[string]
function W($s) { $out.Add($s); Write-Host $s }
W "== Persistence marker"
$m = 'I:\salsanow-persist-test.txt'
if (Test-Path $m) { W ("I:\ KEPT from last session: " + (Get-Content $m)) } else { W "I:\ marker NOT found (first run or I:\ is wiped)" }
Set-Content $m (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
W "== SalsaNOW-related processes (name | pid | parent | command line)"
$all = Get-CimInstance Win32_Process
$all | Where-Object { $_.Name -match 'salsa|strokes|boltz|updater' } | ForEach-Object {
  $par = $all | Where-Object ProcessId -eq $_.ParentProcessId | Select-Object -First 1
  W ("{0} | {1} | parent {2} ({3}) | {4}" -f $_.Name, $_.ProcessId, $_.ParentProcessId, $par.Name, $_.CommandLine)
}
W "== SalsaNOW*.exe files"
foreach ($d in 'I:\', 'I:\Apps\SalsaNOW', 'C:\Users\kiosk\Downloads', 'C:\Users\kiosk\Desktop', 'C:\Users\kiosk\AppData\Local\Temp', 'C:\Program Files (x86)\Steam\steamapps\common\Different Strokes') {
  if (Test-Path $d) { Get-ChildItem $d -Filter 'Salsa*.exe' -ErrorAction SilentlyContinue | ForEach-Object { W ("{0} | {1} bytes | {2}" -f $_.FullName, $_.Length, $_.LastWriteTime) } }
}
W "== Different Strokes folder"
Get-ChildItem 'C:\Program Files (x86)\Steam\steamapps\common\Different Strokes' -ErrorAction SilentlyContinue | ForEach-Object { W ("  {0} | {1}" -f $_.Name, $_.LastWriteTime) }
W "== StartupBatch.bat"
if (Test-Path 'I:\Apps\SalsaNOW\StartupBatch.bat') { Get-Content 'I:\Apps\SalsaNOW\StartupBatch.bat' | ForEach-Object { W "  $_" } } else { W "  (none)" }
W "== Jump into action / settings"
Get-ChildItem 'I:\Apps\SalsaNOW' -Filter '*.json' -ErrorAction SilentlyContinue | ForEach-Object { W ("-- " + $_.Name); Get-Content $_.FullName -TotalCount 40 | ForEach-Object { W "  $_" } }
$out | Set-Content 'I:\salsanow-diag.txt'
W "Saved to I:\salsanow-diag.txt - send Claude a screenshot (scroll up if needed)."
Read-Host 'Enter to close'
