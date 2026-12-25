@echo off
rem SalsaNOW rescue. No admin rights and no browser needed.
rem Gets the latest build if GitHub is reachable, otherwise starts the one already on I:\.
set "D=I:\Apps\SalsaNOW"
if not exist "%D%" mkdir "%D%"
del /f /q "%D%\.salsanow_dl_tag" 2>nul
curl -L --fail --connect-timeout 10 --max-time 90 -o "%D%\rescue.download" https://github.com/eadag25/salsanow-dl/releases/latest/download/SalsaNOW.exe && move /y "%D%\rescue.download" "%D%\SalsaNOW.exe"
del /f /q "%D%\rescue.download" 2>nul
if exist "%D%\SalsaNOW.exe" (start "" /d "%D%" "%D%\SalsaNOW.exe") else (echo No SalsaNOW on I:\ and GitHub is not reachable. & pause)
