@echo off
rem SalsaNOW rescue. No admin rights and no browser needed.
rem Puts the latest build in place of every stale copy, stops the old ones, and starts the new one.
rem A running exe cannot be overwritten but can be renamed away, so the old one is moved aside first.
set "D=I:\Apps\SalsaNOW"
if not exist "%D%" mkdir "%D%"
del /f /q "%D%\.salsanow_dl_tag" 2>nul
set "TMPEXE=%TEMP%\SalsaNOW.latest.exe"
curl -L --fail --connect-timeout 10 --max-time 90 -o "%TMPEXE%" https://github.com/eadag25/salsanow-dl/releases/latest/download/SalsaNOW.exe
if not exist "%TMPEXE%" goto nofetch
for %%F in ("%TMPEXE%") do if %%~zF LSS 100000 goto nofetch

rem Replace the I:\ build.
if exist "%D%\SalsaNOW.exe" move /y "%D%\SalsaNOW.exe" "%D%\SalsaNOW.rescue-old.exe" >nul 2>&1
copy /y "%TMPEXE%" "%D%\SalsaNOW.exe" >nul 2>&1 || move /y "%D%\SalsaNOW.rescue-old.exe" "%D%\SalsaNOW.exe" >nul 2>&1

rem Replace the copies a start path might use instead (Steam game folder, Downloads, Desktop).
for %%R in ("C:\Program Files (x86)\Steam\steamapps\common" "%USERPROFILE%\Downloads" "%USERPROFILE%\Desktop") do (
  for /f "delims=" %%P in ('dir /b /s "%%~R\SalsaNOW*.exe" 2^>nul ^| findstr /i /l /v "Updater Settings .old rescue-old update"') do (
    move /y "%%P" "%%~dpnP.old.exe" >nul 2>&1
    copy /y "%TMPEXE%" "%%P" >nul 2>&1 || move /y "%%~dpnP.old.exe" "%%P" >nul 2>&1
  )
)
del /f /q "%TMPEXE%" 2>nul

rem Stop the old copies; the files on disk are already the new build.
taskkill /f /im SalsaNOW.exe >nul 2>&1
taskkill /f /im ZNOW.exe >nul 2>&1
timeout /t 1 /nobreak >nul
rem One line: SalsaNOW rewrites this file when it starts, cmd must not read further.
start "" /d "%D%" "%D%\SalsaNOW.exe" & exit /b

:nofetch
rem GitHub not reachable: start whatever is on I:\ as it is.
del /f /q "%TMPEXE%" 2>nul
if exist "%D%\SalsaNOW.exe" (start "" /d "%D%" "%D%\SalsaNOW.exe" & exit /b) else (echo No SalsaNOW on I:\ and GitHub is not reachable. & pause)
