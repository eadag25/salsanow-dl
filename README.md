# salsanow-dl

Latest build: https://github.com/eadag25/salsanow-dl/releases/latest/download/SalsaNOW.exe

The releases in this repo are the **fork** builds (self-updating). They are downloaded by SalsaNOW's
own updater, by Steam's "Different Strokes" start path, and by the rescue scripts below.

## Rescue

`rescue.bat` and `rescue.ps1` replace whatever old SalsaNOW.exe is running or lying around on `I:\`
with the latest release and start it. They also delete the legacy `.salsanow_dl_tag`, which old
builds (v12 and older) treat as "already current" and then crash.

No browser and no admin rights needed:

1. Steam → Add a Non-Steam Game → Browse → `C:\Windows\System32\cmd.exe` → start it.
2. In that window:
   `curl -L -o "%TEMP%\rescue.bat" https://raw.githubusercontent.com/eadag25/salsanow-dl/main/rescue.bat && "%TEMP%\rescue.bat"`

PowerShell route (`I:\Apps\SalsaNOW\SilentApps\Powershell\pwsh.exe` as the Non-Steam Game, launch
options `-NoExit -c "irm https://raw.githubusercontent.com/eadag25/salsanow-dl/main/rescue.ps1 | iex"`).
It also kills the running copy, which the cmd route does not.

## Scripts

| File | Purpose |
|---|---|
| `rescue.bat`, `rescue.ps1` | Replace every stale copy with the latest build and start it |
| `fix.ps1` | Same as `rescue.ps1` (kept for older links) |
| `diag.ps1` | Read-only start-chain diagnosis, writes `I:\salsanow-diag.txt` |
