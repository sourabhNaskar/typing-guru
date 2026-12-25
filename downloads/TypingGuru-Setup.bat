@echo off
setlocal EnableExtensions
title Typing Guru
set "BASE=https://raw.githubusercontent.com/sourabhNaskar/typing-guru/main/windows/app"
set "DIR=%LOCALAPPDATA%\Programs\TypingGuru"
set "DATA=%LOCALAPPDATA%\TypingGuru"
set "HTML=%DIR%\app\index.html"

if /i "%~1"=="--run" goto run
if /i "%~1"=="--uninstall" goto uninstall

:install
echo.
echo   Typing Guru - setup
echo   -------------------
echo   This will download the app (about 30 MB) and make a Desktop shortcut.
echo   You can also choose the optional HD animated backgrounds (about 40 MB).
echo   Keep this window open until it says Done.
echo.
if not exist "%DIR%\app\music" mkdir "%DIR%\app\music"
if not exist "%DATA%" mkdir "%DATA%"
if /i not "%~f0"=="%DIR%\TypingGuru.bat" copy /y "%~f0" "%DIR%\TypingGuru.bat" >nul

echo   [1/3] Downloading the app...
call :get index.html 20000 force || goto fail
call :get fox.ico 1000 force || goto fail

echo   [2/3] Downloading music (only what is missing)...
for %%M in (dojo euro intro lofi piano pixel rain synth) do (
  call :get music/%%M.ogg 100000 keep || goto fail
)

echo.
choice /c YN /n /m "  Also download the HD animated backgrounds (about 40 MB, used by Ultra graphics)? [Y/N] "
if errorlevel 2 goto skiphd
if not exist "%DIR%\app\bg" mkdir "%DIR%\app\bg"
for %%M in (sakura neon mist storm stars autumn snow moon) do (
  echo     %%M
  call :get bg/%%M.webm 500000 keep || echo     (could not download %%M, skipping)
)
:skiphd
echo.
echo   [3/3] Making shortcuts...
set "TG_BAT=%DIR%\TypingGuru.bat"
set "TG_DIR=%DIR%"
set "TG_ICO=%DIR%\app\fox.ico"
powershell -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; foreach($f in @([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('Programs'))){ $s=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $f 'Typing Guru.lnk')); $s.TargetPath=$env:TG_BAT; $s.Arguments='--run'; $s.WorkingDirectory=$env:TG_DIR; $s.IconLocation=$env:TG_ICO; $s.WindowStyle=7; $s.Save() }" 2>nul
if errorlevel 1 echo   (Could not make shortcuts. You can still open %DIR%\TypingGuru.bat --run)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\TypingGuru" /v DisplayName /t REG_SZ /d "Typing Guru" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\TypingGuru" /v UninstallString /t REG_SZ /d "\"%DIR%\TypingGuru.bat\" --uninstall" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\TypingGuru" /v DisplayIcon /t REG_SZ /d "%DIR%\app\fox.ico" /f >nul 2>&1
echo.
echo   Done. Opening Typing Guru...
timeout /t 2 /nobreak >nul
start "" "%DIR%\TypingGuru.bat" --run
exit /b 0

:get
rem %1 = file path on GitHub, %2 = smallest believable size in bytes, %3 = force or keep
set "F=%~1"
set "L=%F:/=\%"
set "T=%DIR%\app\%L%"
if /i "%~3"=="keep" if exist "%T%" for %%S in ("%T%") do if %%~zS GEQ %~2 exit /b 0
curl.exe -L -f -s -S --retry 2 -o "%T%.part" "%BASE%/%F%" 2>nul
if errorlevel 1 powershell -NoProfile -NonInteractive -Command "try{[Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri '%BASE%/%F%' -OutFile '%T%.part'}catch{exit 1}" 2>nul
if not exist "%T%.part" exit /b 1
for %%S in ("%T%.part") do if %%~zS LSS %~2 (del "%T%.part" >nul 2>&1 & exit /b 1)
move /y "%T%.part" "%T%" >nul
exit /b 0

:run
set "BR="
for %%P in ("%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe" "%LOCALAPPDATA%\Microsoft\Edge\Application\msedge.exe" "%ProgramFiles%\Google\Chrome\Application\chrome.exe" "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe") do if not defined BR if exist %%P set "BR=%%~P"
if not defined BR (
  echo Typing Guru needs Microsoft Edge or Google Chrome. Neither was found.
  pause
  exit /b 1
)
if not exist "%HTML%" (
  echo The app files are missing. Run TypingGuru-Setup.bat again.
  pause
  exit /b 1
)
for /f "usebackq delims=" %%U in (`powershell -NoProfile -NonInteractive -Command "([Uri]$env:HTML).AbsoluteUri"`) do set "URL=%%U"
if not defined URL set "URL=file:///%HTML:\=/%"
start "" "%BR%" "--app=%URL%" "--user-data-dir=%DATA%\profile" --no-first-run --no-default-browser-check --start-maximized --enable-gpu-rasterization --ignore-gpu-blocklist
exit /b 0

:uninstall
echo.
set /p "OK=  Remove Typing Guru from this PC? (Y/N): "
if /i not "%OK%"=="Y" exit /b 0
powershell -NoProfile -NonInteractive -Command "foreach($f in @([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('Programs'))){ $p=Join-Path $f 'Typing Guru.lnk'; if(Test-Path -LiteralPath $p){Remove-Item -LiteralPath $p} }" 2>nul
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\TypingGuru" /f >nul 2>&1
set /p "PR=  Also delete your progress and profiles? (Y/N): "
if /i "%PR%"=="Y" rd /s /q "%DATA%" 2>nul
start "" /min cmd /c "ping -n 3 127.0.0.1 >nul & rd /s /q "%DIR%""
echo   Removed.
exit /b 0

:fail
echo.
echo   Could not download the app files. Check your internet and run this file again.
echo   If it keeps failing, download the installer .exe from the GitHub page instead.
pause
exit /b 1
