@echo off
setlocal EnableExtensions
title Typing Guru HD backgrounds
set "BASE=https://raw.githubusercontent.com/sourabhNaskar/typing-guru/main/windows/app/bg"
echo.
echo   Typing Guru - HD animated backgrounds (about 40 MB)
echo   They are used when Graphics is set to Ultra.
echo   Keep this window open until it says Done.
echo.
set "D1=%LOCALAPPDATA%\TypingGuru\bg"
set "D2=%LOCALAPPDATA%\Programs\TypingGuru\app\bg"
if exist "%LOCALAPPDATA%\TypingGuru" if not exist "%D1%" mkdir "%D1%"
if exist "%LOCALAPPDATA%\Programs\TypingGuru\app" if not exist "%D2%" mkdir "%D2%"
if not exist "%D1%" if not exist "%D2%" (
  echo   Typing Guru is not installed yet. Install it first, then run this again.
  pause
  exit /b 1
)
for %%M in (sakura neon mist storm stars autumn snow moon) do (
  echo   %%M
  if exist "%D1%" call :get "%D1%" %%M
  if exist "%D2%" call :get "%D2%" %%M
)
echo.
echo   Done. Open Typing Guru, set Graphics to Ultra, and enjoy.
pause
exit /b 0

:get
set "T=%~1\%2.webm"
if exist "%T%" for %%S in ("%T%") do if %%~zS GEQ 500000 exit /b 0
curl.exe -L -f -s -S --retry 2 -o "%T%.part" "%BASE%/%2.webm" 2>nul
if errorlevel 1 powershell -NoProfile -NonInteractive -Command "try{[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri '%BASE%/%2.webm' -OutFile '%T%.part'}catch{exit 1}" 2>nul
if not exist "%T%.part" (echo     could not download %2 & exit /b 1)
for %%S in ("%T%.part") do if %%~zS LSS 500000 (del "%T%.part" >nul 2>&1 & echo     could not download %2 & exit /b 1)
move /y "%T%.part" "%T%" >nul
exit /b 0
