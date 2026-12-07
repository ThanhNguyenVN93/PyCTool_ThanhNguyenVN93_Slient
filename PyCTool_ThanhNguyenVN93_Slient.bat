@echo off
setlocal EnableExtensions EnableDelayedExpansion
title PyCTool_ThanhNguyenVN93_Slient
color 0A

:: ==========================================================
:: 1. TU DONG XIN QUYEN ADMINISTRATOR
:: ==========================================================
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Dang yeu cau quyen Administrator...
    if "%~1"=="" (
        powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    ) else (
        powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%*' -Verb RunAs"
    )
    exit /b
)

:: ==========================================================
:: 2. KIEM TRA HE THONG KHI KHOI DONG
:: ==========================================================
set "IS_LEGACY_WIN=0"
set "OS_NAME=Windows 10/11"
ver | findstr /i "6.1. 6.2. 6.3." >nul 2>&1
if %errorlevel% equ 0 (
    set "IS_LEGACY_WIN=1"
    set "OS_NAME=Windows 7/8 (Fallback)"
)

if defined ProgramFiles(x86) (set "ARCH=64-bit") else (set "ARCH=32-bit")
set "LOG_DIR=%~dp0logs"
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"
for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "TS=%%t"
if not defined TS set "TS=manual"
set "LOG_FILE=%LOG_DIR%\PyCTool_%TS%.log"
echo === PyCTool Log %date% %time% === > "%LOG_FILE%" 2>&1
echo [SYS] OS=%OS_NAME% ARCH=%ARCH% LEGACY=%IS_LEGACY_WIN% >> "%LOG_FILE%" 2>&1

set "WINGET_STATUS=San sang"
if "%IS_LEGACY_WIN%"=="1" (
    set "WINGET_STATUS=Khong ho tro (Dung Direct Download)"
    call :WIN7_ENABLE_TLS12_REG
) else (
    where winget >nul 2>&1
    if errorlevel 1 (
        echo [!] Chua co WinGet. Dang tu dong cai dat App Installer...
        call :INSTALL_WINGET
        where winget >nul 2>&1
        if errorlevel 1 (
            set "WINGET_STATUS=Loi (Vui long cai App Installer tu Store)"
        )
    )
)

:: ==========================================================
:: 2b. TU DONG DAT DNS 1.1.1.1 / 8.8.8.8 & CHAN IPV6
:: ==========================================================
call :AUTO_NETWORK_SETUP

if /i "%~1"=="--resume" goto INSTALL_ALL

:: ==========================================================
:: MENU CHINH (2 CHE DO: FULL / TUY CHON)
:: ==========================================================
:MAIN_MENU
cls
echo.
echo ============================================================
echo             *** PyCTool - ThanhNguyenVN93 ***
echo            TOOL CAI DAT PHAN MEM CO BAN SILENT
echo ============================================================
echo  He dieu hanh : %OS_NAME% (%ARCH%)
echo  WinGet       : %WINGET_STATUS%
echo  Mang / DNS   : %AUTO_NET_STATUS%
echo ============================================================
echo.
echo  [1] Cai FULL COMBO (Tat ca app ^& runtime + don rac)
echo  [2] Cai TUY CHON   (Chon tung app hoac nhap nhieu so)
echo  [3] Cap nhat tat ca ung dung (winget upgrade --all)
if "%IS_LEGACY_WIN%"=="1" (
echo  [4] Cai Ban Va Win 7 (KB3140245 TLS1.2 + KB4474419 SHA-2 + .NET 4.8)
)
echo  [5] Tuy chinh DNS ^& Mang (AdGuard, Google, DHCP, IPv6)
echo  [6] Bat .NET Framework 3.5 (DISM NetFx3)
echo  [0] Thoat
echo.
echo ============================================================
set "mchoice="
set /p "mchoice=Nhap lua chon cua ban: "

if "%mchoice%"=="1" goto INSTALL_ALL
if "%mchoice%"=="2" goto CUSTOM_MENU
if "%mchoice%"=="3" goto UPGRADE_ALL
if "%mchoice%"=="4" if "%IS_LEGACY_WIN%"=="1" (call :WIN7_PREPARE & pause & goto MAIN_MENU)
if "%mchoice%"=="5" goto DNS_MENU
if "%mchoice%"=="6" (call :ENABLE_NET35 & pause & goto MAIN_MENU)
if "%mchoice%"=="0" goto EXIT_SCRIPT

echo [!] Lua chon khong hop le.
timeout /t 2 >nul
goto MAIN_MENU

:: ==========================================================
:: XAC NHAN CAI FULL COMBO
:: ==========================================================
:CONFIRM_FULL
echo.
set "confirm="
set /p "confirm=Ban chac chan muon cai TAT CA? (Y/N): "
if /i "%confirm%"=="Y" goto INSTALL_ALL
goto MAIN_MENU

:: ==========================================================
:: MENU TUY CHON (HO TRO NHAP NHIEU SO: VD "1 2 5 9")
:: ==========================================================
:CUSTOM_MENU
cls
echo.
echo ============================================================
echo        PyCTool - CHE DO TUY CHON (CUSTOM)
echo ============================================================
echo  [1]  VLC Media Player        [9]  TriKey (Auto Admin)
echo  [3]  Notepad++               [10] Visual C++ (2005-2022)
echo  [4]  Mozilla Firefox         [11] .NET Desktop (6.0 ^& 8.0)
echo  [5]  7-Zip                   [12] DirectX End-User
echo  [6]  Supermium (Win 7/10/11) [14] Telegram Desktop
echo  [7]  SumatraPDF              [15] ShareX (Chup man hinh)
echo  [8]  Everything Search       [16] Full Font Tieng Viet
echo.
echo  [0]  Quay lai Menu chinh
echo ============================================================
echo  Meo: Co the nhap nhieu so cach nhau bang dau cach (VD: 1 5 6 9)
echo.
set "choices="
set /p "choices=Nhap cac muc muon cai: "

if "%choices%"=="0" goto MAIN_MENU
if "%choices%"=="" goto CUSTOM_MENU

for %%i in (%choices%) do (
    if "%%i"=="1"  call :INSTALL "VideoLAN.VLC" "VLC Media Player"
    if "%%i"=="3"  call :INSTALL "Notepad++.Notepad++" "Notepad++"
    if "%%i"=="4"  call :INSTALL "Mozilla.Firefox" "Mozilla Firefox"
    if "%%i"=="5"  call :INSTALL "7zip.7zip" "7-Zip"
    if "%%i"=="6"  call :INSTALL_SUPERMIUM
    if "%%i"=="7"  call :INSTALL "SumatraPDF.SumatraPDF" "SumatraPDF"
    if "%%i"=="8"  call :INSTALL "voidtools.Everything" "Everything Search"
    if "%%i"=="9"  call :INSTALL_TRIKEY
    if "%%i"=="10" call :INSTALL_VCPP
    if "%%i"=="11" call :INSTALL_DOTNET
    if "%%i"=="12" call :INSTALL_DIRECTX
    if "%%i"=="14" call :INSTALL "Telegram.TelegramDesktop" "Telegram Desktop"
    if "%%i"=="15" call :INSTALL "ShareX.ShareX" "ShareX"
    if "%%i"=="16" call :INSTALL_VN_FONTS
)

call :CLEANUP_DOWNLOADS
echo.
echo [OK] Da hoan tat cac muc da chon!
pause
goto CUSTOM_MENU

:: ==========================================================
:: BAT TLS 1.2 REGISTRY CHO WIN 7
:: ==========================================================
:WIN7_ENABLE_TLS12_REG
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2\Client" /v "DisabledByDefault" /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2\Client" /v "Enabled" /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Internet Settings\WinHttp" /v "DefaultSecureProtocols" /t REG_DWORD /d 2048 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Internet Settings\WinHttp" /v "DefaultSecureProtocols" /t REG_DWORD /d 2048 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Internet Settings" /v "SecureProtocols" /t REG_DWORD /d 2688 /f >nul 2>&1
reg add "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Internet Settings" /v "SecureProtocols" /t REG_DWORD /d 2688 /f >nul 2>&1
exit /b

:: ==========================================================
:: CAI KB3140245 (TLS 1.2) + KB4474419 (SHA-2) + .NET 4.8 CHO WIN 7
:: ==========================================================
:WIN7_PREPARE
echo.
echo ============================================================
echo    CHUAN BI WINDOWS 7 (KB3140245 TLS 1.2 + KB4474419 SHA-2)
echo ============================================================
call :WIN7_ENABLE_TLS12_REG

if defined ProgramFiles(x86) (
    set "KB3140245_URL=http://catalog.s.download.windowsupdate.com/c/msdownload/update/software/updt/2016/04/windows6.1-kb3140245-x64_5b067ffb69a94a6e5f9da89ceb8a4c2a53a54c19.msu"
    set "KB4474419_URL=http://download.windowsupdate.com/c/msdownload/update/software/secu/2019/09/windows6.1-kb4474419-v3-x64_b5614c6cea5cb4e198717789633dca16308ef79c.msu"
) else (
    set "KB3140245_URL=http://catalog.s.download.windowsupdate.com/c/msdownload/update/software/updt/2016/04/windows6.1-kb3140245-x86_cdafb409afbe28db07e2254f40047774a0654f18.msu"
    set "KB4474419_URL=http://download.windowsupdate.com/c/msdownload/update/software/secu/2019/09/windows6.1-kb4474419-v3-x86_0f687d50402790f340087c576886501b3223bec6.msu"
)

echo [1/2] Dang tai va cai KB3140245 (TLS 1.2)...
call :DOWNLOAD_FILE "%KB3140245_URL%" "%TEMP%\kb3140245.msu"
if exist "%TEMP%\kb3140245.msu" (
    wusa.exe "%TEMP%\kb3140245.msu" /quiet /norestart
    del /f /q "%TEMP%\kb3140245.msu" >nul 2>&1
    echo [OK] Da cai KB3140245.
) else (
    echo [!] Khong tai duoc KB3140245.
)

echo [2/2] Dang tai va cai KB4474419 (SHA-2)...
call :DOWNLOAD_FILE "%KB4474419_URL%" "%TEMP%\kb4474419.msu"
if exist "%TEMP%\kb4474419.msu" (
    wusa.exe "%TEMP%\kb4474419.msu" /quiet /norestart
    del /f /q "%TEMP%\kb4474419.msu" >nul 2>&1
    echo [OK] Da cai KB4474419.
) else (
    echo [!] Khong tai duoc KB4474419.
)

echo.
echo ============================================================
echo  Da cai xong 2 ban va KB3140245 ^& KB4474419!
echo  May se tu dong KHOI DONG LAI sau 10 giay de ap dung...
echo  (Nhan Ctrl+C neu muon huy)
echo ============================================================
timeout /t 10
shutdown /r /t 0
timeout /t 30 >nul
exit /b 0

:: ==========================================================
:: HAM TU DONG CAI DAT WINGET (WIN 10/11)
:: ==========================================================
:INSTALL_WINGET
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
  "try { " ^
  "  $ProgressPreference = 'SilentlyContinue'; " ^
  "  $out = '$env:TEMP\Microsoft.DesktopAppInstaller.msixbundle'; " ^
  "  Invoke-WebRequest -Uri 'https://aka.ms/getwinget' -OutFile $out -UseBasicParsing; " ^
  "  Add-AppxPackage -Path $out; " ^
  "  Remove-Item $out -Force -ErrorAction SilentlyContinue; " ^
  "} catch { exit 1 }"
exit /b

:: ==========================================================
:: HAM TAI FILE DA NANG (HO TRO CA WIN 7 QUA CERTUTIL/BITSADMIN)
:: ==========================================================
:DOWNLOAD_FILE
set "DL_URL=%~1"
set "DL_OUT=%~2"
if exist "%DL_OUT%" del /f /q "%DL_OUT%" >nul 2>&1

if "%IS_LEGACY_WIN%"=="1" (
    if exist "%~dp0wget.exe" (
        echo "[DL] Trying wget.exe: %DL_URL%" >> "%LOG_FILE%" 2>&1
        "%~dp0wget.exe" --no-check-certificate -q -O "%DL_OUT%" "%DL_URL%" >> "%LOG_FILE%" 2>&1
        if !errorlevel! neq 0 if exist "%DL_OUT%" del /f /q "%DL_OUT%" >nul 2>&1
    )
    if not exist "%DL_OUT%" if exist "%~dp0curl.exe" (
        echo "[DL] Trying curl.exe: %DL_URL%" >> "%LOG_FILE%" 2>&1
        "%~dp0curl.exe" -L -k -s -o "%DL_OUT%" "%DL_URL%" >> "%LOG_FILE%" 2>&1
        if !errorlevel! neq 0 if exist "%DL_OUT%" del /f /q "%DL_OUT%" >nul 2>&1
    )
    if not exist "%DL_OUT%" (
        echo "[DL] Trying certutil: %DL_URL%" >> "%LOG_FILE%" 2>&1
        certutil -urlcache -split -f "%DL_URL%" "%DL_OUT%" >> "%LOG_FILE%" 2>&1
        if !errorlevel! neq 0 if exist "%DL_OUT%" del /f /q "%DL_OUT%" >nul 2>&1
    )
    if not exist "%DL_OUT%" (
        echo [DL] Trying bitsadmin... >> "%LOG_FILE%" 2>&1
        bitsadmin /transfer "PyCDL" /download /priority normal "%DL_URL%" "%DL_OUT%" >> "%LOG_FILE%" 2>&1
        if !errorlevel! neq 0 if exist "%DL_OUT%" del /f /q "%DL_OUT%" >nul 2>&1
    )
    if not exist "%DL_OUT%" (
        echo [DL] Trying PowerShell WebClient TLS 1.2... >> "%LOG_FILE%" 2>&1
        powershell -sta -NoProfile -ExecutionPolicy Bypass -Command ^
          "try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]3072; (New-Object System.Net.WebClient).DownloadFile('%DL_URL%', '%DL_OUT%') } catch { Write-Host $_.Exception.Message; exit 1 }" >> "%LOG_FILE%" 2>&1
    )
) else (
    powershell -sta -NoProfile -ExecutionPolicy Bypass -Command ^
      "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; " ^
      "$ErrorActionPreference = 'Stop'; " ^
      "Invoke-WebRequest -Uri '%DL_URL%' -OutFile '%DL_OUT%' -UseBasicParsing"
)
exit /b

:: ==========================================================
:: HAM CAI DAT QUA WINGET
:: ==========================================================
:INSTALL
set "PKG_ID=%~1"
set "APP_NAME=%~2"
echo.
echo ------------------------------------------------------------
echo Dang cai dat %APP_NAME% (%PKG_ID%)...
echo ------------------------------------------------------------
if "%IS_LEGACY_WIN%"=="1" (
    call :INSTALL_LEGACY "%PKG_ID%" "%APP_NAME%"
) else (
    winget install --id "%PKG_ID%" -e --source winget --silent --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
        echo [!] That bai hoac da cai san: %APP_NAME%
    ) else (
        echo [OK] Hoan tat: %APP_NAME%
    )
)
exit /b

:: ==========================================================
:: HAM CAI DAT DIRECT DOWNLOAD CHO WIN 7/8 (FALLBACK)
:: ==========================================================
:INSTALL_LEGACY
set "L_ID=%~1"
set "L_NAME=%~2"
set "L_URL="
set "L_ARGS=/S"
set "L_OUT=%TEMP%\legacy_setup.exe"

if "%L_ID%"=="VideoLAN.VLC" (
    if "%ARCH%"=="64-bit" (set "L_URL=https://download.videolan.org/pub/videolan/vlc/3.0.21/win64/vlc-3.0.21-win64.exe") else (set "L_URL=https://download.videolan.org/pub/videolan/vlc/3.0.21/win32/vlc-3.0.21-win32.exe")
)
if "%L_ID%"=="Notepad++.Notepad++" (
    if "%ARCH%"=="64-bit" (set "L_URL=https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.6.9/npp.8.6.9.Installer.x64.exe") else (set "L_URL=https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v8.6.9/npp.8.6.9.Installer.exe")
)
if "%L_ID%"=="Mozilla.Firefox" (
    if "%ARCH%"=="64-bit" (set "L_URL=https://download.mozilla.org/?product=firefox-esr-latest-ssl&os=win64&lang=vi") else (set "L_URL=https://download.mozilla.org/?product=firefox-esr-latest-ssl&os=win&lang=vi")
)
if "%L_ID%"=="7zip.7zip" (
    if "%ARCH%"=="64-bit" (set "L_URL=https://www.7-zip.org/a/7z2408-x64.exe") else (set "L_URL=https://www.7-zip.org/a/7z2408.exe")
)
if "%L_ID%"=="SumatraPDF.SumatraPDF" (
    if "%ARCH%"=="64-bit" (set "L_URL=https://www.sumatrapdfreader.org/dl/rel/3.4.6/SumatraPDF-3.4.6-64-install.exe") else (set "L_URL=https://www.sumatrapdfreader.org/dl/rel/3.4.6/SumatraPDF-3.4.6-install.exe")
    set "L_ARGS=-s -install"
)
if "%L_ID%"=="voidtools.Everything" (
    if "%ARCH%"=="64-bit" (set "L_URL=https://www.voidtools.com/Everything-1.4.1.1026.x64-Setup.exe") else (set "L_URL=https://www.voidtools.com/Everything-1.4.1.1026.x86-Setup.exe")
)
if "%L_ID%"=="VNG.Zalo" (
    set "L_URL=https://res-zaloapp-aka.zdn.vn/pc/ZaloSetup-24.8.1.exe"
)
if "%L_ID%"=="Telegram.TelegramDesktop" (
    if "%ARCH%"=="64-bit" (set "L_URL=https://github.com/telegramdesktop/tdesktop/releases/download/v5.10.3/tsetup-x64.5.10.3.exe") else (set "L_URL=https://github.com/telegramdesktop/tdesktop/releases/download/v5.10.3/tsetup.5.10.3.exe")
    set "L_ARGS=/VERYSILENT /NORESTART"
)
if "%L_ID%"=="ShareX.ShareX" (
    set "L_URL=https://github.com/ShareX/ShareX/releases/download/v16.1.0/ShareX-16.1.0-setup.exe"
    set "L_ARGS=/VERYSILENT /NORESTART"
)

if not defined L_URL (
    echo [!] Chua co link fallback cho %L_NAME%.
    exit /b
)

call :DOWNLOAD_FILE "%L_URL%" "%L_OUT%"
if exist "%L_OUT%" (
    echo Dang cai dat %L_NAME%...
    start /wait "" "%L_OUT%" %L_ARGS%
    del /f /q "%L_OUT%" >nul 2>&1
    echo [OK] Hoan tat: %L_NAME%
) else (
    echo [!] Khong tai duoc %L_NAME%.
)
exit /b

:: ==========================================================
:: HAM TAI VA CAI GOOGLE CHROME (CHU Y: WIN 7 KHONG HO TRO)
:: ==========================================================
:INSTALL_CHROME
echo.
echo ------------------------------------------------------------
echo Dang cai dat Google Chrome...
echo ------------------------------------------------------------
if "%IS_LEGACY_WIN%"=="1" (
    echo [!] Google Chrome da ngung ho tro Win 7/8. Hay dung [6] Supermium!
    exit /b
)
set "CHROME_SETUP=%TEMP%\ChromeSetup.exe"
call :DOWNLOAD_FILE "https://dl.google.com/chrome/install/ChromeSetup.exe" "%CHROME_SETUP%"
if not exist "%CHROME_SETUP%" (
    echo [!] Loi khi tai ChromeSetup.exe.
) else (
    start /wait "" "%CHROME_SETUP%" /silent /install
    echo [OK] Hoan tat cai dat Google Chrome.
)
if exist "%CHROME_SETUP%" del /f /q "%CHROME_SETUP%" >nul 2>&1
exit /b

:: ==========================================================
:: HAM TAI VA CAI SUPERMIUM (HO TRO WIN 7/8/10/11)
:: ==========================================================
:INSTALL_SUPERMIUM
echo.
echo ------------------------------------------------------------
echo Dang cai dat Supermium Browser...
echo ------------------------------------------------------------
if "%IS_LEGACY_WIN%"=="0" (
    winget install --id "win32ss.Supermium" -e --source winget --silent --accept-package-agreements --accept-source-agreements
    if not errorlevel 1 (
        echo [OK] Hoan tat Supermium.
        exit /b
    )
)
set "SUP_EXE=%TEMP%\supermium_setup.exe"
if "%ARCH%"=="64-bit" (
    call :DOWNLOAD_FILE "https://github.com/win32ss/supermium/releases/download/v126-r6/supermium_126_64_setup.exe" "%SUP_EXE%"
) else (
    call :DOWNLOAD_FILE "https://github.com/win32ss/supermium/releases/download/v126-r6/supermium_126_32_setup.exe" "%SUP_EXE%"
)
if exist "%SUP_EXE%" (
    start /wait "" "%SUP_EXE%" /S /silent
    del /f /q "%SUP_EXE%" >nul 2>&1
    echo [OK] Hoan tat Supermium.
) else (
    echo [!] Khong tai duoc Supermium.
)
exit /b

:: ==========================================================
:: HAM CAI TRIKEY (THAY CHO EVKEY)
:: ==========================================================
:INSTALL_TRIKEY
set "TRIKEY_DIR=C:\TriKey"
set "TRIKEY_ZIP=%TEMP%\TriKey.zip"
echo.
echo ------------------------------------------------------------
echo Dang tai TriKey v1.0.0 (.NET 4.8) tu GitHub...
echo ------------------------------------------------------------
if not exist "%TRIKEY_DIR%" mkdir "%TRIKEY_DIR%"

call :DOWNLOAD_FILE "https://github.com/ThanhNguyenVN93/frm_trikey/releases/download/v1.0.0/TriKey-v1.0.0-net48.zip" "%TRIKEY_ZIP%"
echo [TRIKEY] After download, checking %TRIKEY_ZIP% >> "%LOG_FILE%" 2>&1

if not exist "%TRIKEY_ZIP%" (
    echo [!] Loi khi tai TriKey. Kiem tra lai ket noi mang.
    if "%IS_LEGACY_WIN%"=="1" echo     Win 7 can chay muc [4] cai KB3140245 TLS 1.2 va khoi dong lai may de tai tu GitHub
    exit /b
)

for %%A in ("%TRIKEY_ZIP%") do (
    echo [OK] Da tai TriKey.zip - %%~zA bytes. Dang giai nen...
    echo [TRIKEY] Zip size = %%~zA bytes >> "%LOG_FILE%" 2>&1
)

:: Giai nen dong bo (uu tien 7z.exe, ZipFile .NET 4.5+, du phong Shell.Application -sta)
if exist "%ProgramFiles%\7-Zip\7z.exe" (
    "%ProgramFiles%\7-Zip\7z.exe" x "%TRIKEY_ZIP%" -o"%TRIKEY_DIR%" -y >> "%LOG_FILE%" 2>&1
) else (
    powershell -sta -NoProfile -ExecutionPolicy Bypass -Command ^
      "try { " ^
      "  Add-Type -AssemblyName System.IO.Compression.FileSystem; " ^
      "  [System.IO.Compression.ZipFile]::ExtractToDirectory('%TRIKEY_ZIP%', '%TRIKEY_DIR%'); " ^
      "  Write-Host '[TRIKEY] ZipFile OK'; " ^
      "} catch { " ^
      "  Write-Host '[!] ZipFile loi:' $_.Exception.Message; " ^
      "  $s = New-Object -ComObject Shell.Application; " ^
      "  $z = $s.NameSpace('%TRIKEY_ZIP%'); " ^
      "  $d = $s.NameSpace('%TRIKEY_DIR%'); " ^
      "  if ($z -and $d) { $d.CopyHere($z.Items(), 16); Start-Sleep -Seconds 5; Write-Host '[TRIKEY] Shell.Application done' } else { Write-Host '[TRIKEY] Shell.Application null' } " ^
      "}" >> "%LOG_FILE%" 2>&1
)
dir /b "%TRIKEY_DIR%" >> "%LOG_FILE%" 2>&1

if exist "%TRIKEY_ZIP%" del /f /q "%TRIKEY_ZIP%" >nul 2>&1

set "TRIKEY_EXE="
for /f "delims=" %%f in ('dir /b /s "%TRIKEY_DIR%\*TriKey*.exe" 2^>nul') do (
    if not defined TRIKEY_EXE set "TRIKEY_EXE=%%f"
)

if defined TRIKEY_EXE (
    powershell -sta -NoProfile -ExecutionPolicy Bypass -Command ^
      "$ws = New-Object -ComObject WScript.Shell; " ^
      "$s = $ws.CreateShortcut([Environment]::GetFolderPath('Desktop') + '\TriKey.lnk'); " ^
      "$s.TargetPath = '!TRIKEY_EXE!'; $s.WorkingDirectory = '%TRIKEY_DIR%'; $s.Save()" >nul 2>&1
    schtasks /create /tn "TriKey_AutoStart" /tr "\"!TRIKEY_EXE!\"" /sc onlogon /rl highest /f >nul 2>&1
    powershell -NoProfile -Command "Start-Process -FilePath '!TRIKEY_EXE!' -Verb RunAs" >nul 2>&1
    echo [OK] Da cai dat va khoi chay TriKey!
) else (
    echo [!] Khong tim thay file chay TriKey trong %TRIKEY_DIR%.
)
exit /b

:: ==========================================================
:: HAM CAI VISUAL C++ FULL (2005 - 2022)
:: ==========================================================
:INSTALL_VCPP
echo.
echo ------------------------------------------------------------
echo Dang cai dat Visual C++ Redistributable FULL...
echo ------------------------------------------------------------
if "%IS_LEGACY_WIN%"=="1" (
    set "VCPP_EXE=%TEMP%\vcpp_aio.exe"
    call :DOWNLOAD_FILE "https://github.com/abbodi1406/vcredist/releases/latest/download/VisualCppRedist_AIO_x86_x64.exe" "!VCPP_EXE!"
    if exist "!VCPP_EXE!" (
        start /wait "" "!VCPP_EXE!" /ai /gm2
        del /f /q "!VCPP_EXE!" >nul 2>&1
        echo [OK] Hoan tat Visual C++ AIO.
    ) else (
        echo [!] Khong tai duoc Visual C++ AIO.
    )
) else (
    for %%p in (2005.x86 2005.x64 2008.x86 2008.x64 2010.x86 2010.x64 2012.x86 2012.x64 2013.x86 2013.x64 2015+.x86 2015+.x64) do (
        call :INSTALL "Microsoft.VCRedist.%%p" "VC++ %%p"
    )
)
exit /b

:: ==========================================================
:: HAM CAI .NET DESKTOP RUNTIME (6.0 & 8.0)
:: ==========================================================
:INSTALL_DOTNET
echo.
echo ------------------------------------------------------------
echo Dang cai dat .NET Desktop Runtime...
echo ------------------------------------------------------------
if "%IS_LEGACY_WIN%"=="1" (
    echo [!] Win 7/8: Cai .NET Framework 4.8 va .NET 6 Desktop Runtime...
    set "NDP48_EXE=%TEMP%\ndp48.exe"
    call :DOWNLOAD_FILE "https://download.visualstudio.microsoft.com/download/pr/2d6bb6b2-226a-4baa-bdec-798822606ff1/8494001c276a4b96804cde7829c04d7f/ndp48-x86-x64-allos-enu.exe" "!NDP48_EXE!"
    if exist "!NDP48_EXE!" (
        echo Dang cai dat .NET Framework 4.8...
        start /wait "" "!NDP48_EXE!" /q /norestart
        del /f /q "!NDP48_EXE!" >nul 2>&1
        echo [OK] Hoan tat .NET Framework 4.8.
    ) else (
        echo [!] Khong tai duoc .NET Framework 4.8.
    )
    set "DOTNET6_EXE=%TEMP%\dotnet6-desktop-runtime.exe"
    if "%ARCH%"=="64-bit" (
        call :DOWNLOAD_FILE "https://aka.ms/dotnet/6.0/windowsdesktop-runtime-win-x64.exe" "!DOTNET6_EXE!"
    ) else (
        call :DOWNLOAD_FILE "https://aka.ms/dotnet/6.0/windowsdesktop-runtime-win-x86.exe" "!DOTNET6_EXE!"
    )
    if exist "!DOTNET6_EXE!" (
        start /wait "" "!DOTNET6_EXE!" /install /quiet /norestart
        del /f /q "!DOTNET6_EXE!" >nul 2>&1
        echo [OK] Hoan tat .NET 6 Desktop Runtime.
    ) else (
        echo [!] Khong tai duoc .NET 6 Desktop Runtime.
    )
) else (
    call :INSTALL "Microsoft.DotNet.DesktopRuntime.6" ".NET Desktop Runtime 6.0"
    call :INSTALL "Microsoft.DotNet.DesktopRuntime.8" ".NET Desktop Runtime 8.0"
)
exit /b

:: ==========================================================
:: HAM CAI DIRECTX END-USER RUNTIME
:: ==========================================================
:INSTALL_DIRECTX
echo.
echo ------------------------------------------------------------
echo Dang cai dat DirectX End-User Runtime...
echo ------------------------------------------------------------
if "%IS_LEGACY_WIN%"=="1" (
    set "DX_EXE=%TEMP%\dxwebsetup.exe"
    call :DOWNLOAD_FILE "https://download.microsoft.com/download/1/7/1/1718CCC4-6315-4D8E-9543-8E28A4E18C4C/dxwebsetup.exe" "!DX_EXE!"
    if exist "!DX_EXE!" (
        start /wait "" "!DX_EXE!" /Q
        del /f /q "!DX_EXE!" >nul 2>&1
        echo [OK] Hoan tat DirectX.
    ) else (
        echo [!] Khong tai duoc DirectX.
    )
) else (
    call :INSTALL "Microsoft.DirectX" "DirectX End-User Runtime"
)
exit /b

:: ==========================================================
:: HAM CAI FULL FONT TIENG VIET
:: ==========================================================
:INSTALL_VN_FONTS
set "FONT_ZIP=%TEMP%\vn-fonts.zip"
set "FONT_DIR=%TEMP%\vn-fonts"
echo.
echo ------------------------------------------------------------
echo Dang tai va cai dat Full Font Tieng Viet...
echo ------------------------------------------------------------
call :DOWNLOAD_FILE "https://files.nentang.vn/uploads/2022/11/VNI-Full.zip" "%FONT_ZIP%"
if not exist "%FONT_ZIP%" (
    echo [!] Khong tai duoc bo Font Tieng Viet.
) else (
    if not exist "%FONT_DIR%" mkdir "%FONT_DIR%"
    if exist "%ProgramFiles%\7-Zip\7z.exe" (
        "%ProgramFiles%\7-Zip\7z.exe" x "%FONT_ZIP%" -o"%FONT_DIR%" -y >> "%LOG_FILE%" 2>&1
    ) else (
        powershell -sta -NoProfile -ExecutionPolicy Bypass -Command ^
          "$s = New-Object -ComObject Shell.Application; " ^
          "$z = $s.NameSpace('%FONT_ZIP%'); " ^
          "$d = $s.NameSpace('%FONT_DIR%'); " ^
          "if ($z -and $d) { $d.CopyHere($z.Items(), 16); Start-Sleep -Seconds 5 }" >> "%LOG_FILE%" 2>&1
    )
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "$regPath = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'; " ^
      "$list = Get-ChildItem -Path '%FONT_DIR%' -Include *.ttf,*.otf,*.fon -Recurse; " ^
      "Write-Host ('[FONTS] Installing ' + $list.Count + ' font files (silent overwrite)'); " ^
      "$list | ForEach-Object { " ^
      "  Copy-Item -Path $_.FullName -Destination (Join-Path $env:WINDIR ('Fonts\' + $_.Name)) -Force -ErrorAction SilentlyContinue; " ^
      "  $type = if ($_.Extension -eq '.otf') { '(OpenType)' } else { '(TrueType)' }; " ^
      "  Set-ItemProperty -Path $regPath -Name ($_.BaseName + ' ' + $type) -Value $_.Name -Force -ErrorAction SilentlyContinue " ^
      "}" >> "%LOG_FILE%" 2>&1
    echo [OK] Da cai dat xong Full Font Tieng Viet!
)
if exist "%FONT_ZIP%" del /f /q "%FONT_ZIP%" >nul 2>&1
if exist "%FONT_DIR%" rd /s /q "%FONT_DIR%" >nul 2>&1
exit /b

:: ==========================================================
:: DON DEP FILE TAM
:: ==========================================================
:CLEANUP_DOWNLOADS
if exist "%TEMP%\ChromeSetup.exe" del /f /q "%TEMP%\ChromeSetup.exe" >nul 2>&1
if exist "%TEMP%\TriKey.zip" del /f /q "%TEMP%\TriKey.zip" >nul 2>&1
if exist "%TEMP%\dxwebsetup.exe" del /f /q "%TEMP%\dxwebsetup.exe" >nul 2>&1
if exist "%TEMP%\dotnet6-desktop-runtime.exe" del /f /q "%TEMP%\dotnet6-desktop-runtime.exe" >nul 2>&1
if exist "%TEMP%\vn-fonts.zip" del /f /q "%TEMP%\vn-fonts.zip" >nul 2>&1
if exist "%TEMP%\vn-fonts" rd /s /q "%TEMP%\vn-fonts" >nul 2>&1
if exist "%TEMP%\WinGet" rd /s /q "%TEMP%\WinGet" >nul 2>&1
exit /b

:: ==========================================================
:: CAI DAT TAT CA (FULL COMBO)
:: ==========================================================
:INSTALL_ALL
cls
echo ============================================================
echo        PyCTool - DANG CAI DAT FULL COMBO
echo ============================================================
if "%IS_LEGACY_WIN%"=="1" (
    wmic qfe get HotFixID 2>nul | findstr /i "3140245" >nul 2>&1
    if errorlevel 1 (
        reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\RunOnce" /v "PyCTool_Resume" /t REG_SZ /d "cmd /c start \"\" \"%~f0\" --resume" /f >nul 2>&1
        call :WIN7_PREPARE
    )
)
call :INSTALL "VideoLAN.VLC" "VLC Media Player"
call :INSTALL "Notepad++.Notepad++" "Notepad++"
if "%IS_LEGACY_WIN%"=="0" call :INSTALL "Mozilla.Firefox" "Mozilla Firefox"
call :INSTALL_SUPERMIUM
call :INSTALL "SumatraPDF.SumatraPDF" "SumatraPDF"
call :INSTALL "voidtools.Everything" "Everything Search"
call :INSTALL_VCPP
call :ENABLE_NET35
call :INSTALL_DOTNET
call :INSTALL_DIRECTX
call :INSTALL "Telegram.TelegramDesktop" "Telegram Desktop"
call :INSTALL "ShareX.ShareX" "ShareX"
call :INSTALL_VN_FONTS
call :INSTALL_TRIKEY
call :INSTALL_WINCLEAN_7ZIP
call :CLEANUP_DOWNLOADS

echo.
echo ============================================================
echo        HOAN TAT CAI DAT TOAN BO UNG DUNG!
echo ============================================================
pause
goto MAIN_MENU

:UPGRADE_ALL
cls
echo ============================================================
echo        DANG CAP NHAT TAT CA UNG DUNG...
echo ============================================================
if "%IS_LEGACY_WIN%"=="1" (
    echo [!] Win 7/8 khong ho tro winget upgrade.
) else (
    winget upgrade --all --accept-package-agreements --accept-source-agreements
)
call :CLEANUP_DOWNLOADS
pause
goto MAIN_MENU

:: ==========================================================
:: TIEN ICH MANG & DNS (TUONG THICH WIN 7 - WIN 10/11)
:: ==========================================================
:AUTO_NETWORK_SETUP
echo [AUTO] Dang dat DNS 1.1.1.1 / 8.8.8.8 va chan IPv6...
call :DNS_SET_SILENT "1.1.1.1" "8.8.8.8"
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" /v DisabledComponents /t REG_DWORD /d 255 /f >nul 2>&1
set "AUTO_NET_STATUS=DNS 1.1.1.1 / 8.8.8.8 + Da chan IPv6"
echo [NET] Auto setup DNS 1.1.1.1 / 8.8.8.8 and Disabled IPv6 (0xff) >> "%LOG_FILE%" 2>&1
exit /b

:DNS_MENU
cls
echo.
echo ============================================================
echo           TUY CHINH DNS ^& MANG (WIN 7 - WIN 10/11)
echo ============================================================
echo  Trang thai   : %AUTO_NET_STATUS%
echo ============================================================
echo.
echo  [1] Flush DNS ^& Renew IP
echo  [2] DNS Cloudflare        (1.1.1.1 / 1.0.0.1)
echo  [3] DNS AdGuard (Chan QC) (94.140.14.14 / 94.140.15.15)
echo  [4] DNS Google            (8.8.8.8 / 8.8.4.4)
echo  [5] DNS Cloudflare+Google (1.1.1.1 / 8.8.8.8)
echo  [6] Khoi phuc DNS mac dinh (DHCP tu dong)
echo  [7] Tat IPv6              (Registry DisabledComponents=0xff)
echo  [8] Bat lai IPv6          (Xoa DisabledComponents)
echo  [9] Xem trang thai mang   (IPv4, DNS, IPv6)
echo  [R] Reset Winsock ^& TCP/IP (Sua loi mang cung dau)
echo  [C] Combo 1-Click         (Flush DNS + AdGuard + Tat IPv6)
echo  [0] Quay lai Menu chinh
echo.
echo ============================================================
set "dchoice="
set /p "dchoice=Nhap lua chon cua ban: "

if /i "%dchoice%"=="1" (call :NET_FLUSH & pause & goto DNS_MENU)
if /i "%dchoice%"=="2" (call :DNS_SET "1.1.1.1" "1.0.0.1" "Cloudflare" & pause & goto DNS_MENU)
if /i "%dchoice%"=="3" (call :DNS_SET "94.140.14.14" "94.140.15.15" "AdGuard" & pause & goto DNS_MENU)
if /i "%dchoice%"=="4" (call :DNS_SET "8.8.8.8" "8.8.4.4" "Google" & pause & goto DNS_MENU)
if /i "%dchoice%"=="5" (call :DNS_SET "1.1.1.1" "8.8.8.8" "Cloudflare + Google" & pause & goto DNS_MENU)
if /i "%dchoice%"=="6" (call :DNS_DHCP & pause & goto DNS_MENU)
if /i "%dchoice%"=="7" (call :IPV6_DISABLE & pause & goto DNS_MENU)
if /i "%dchoice%"=="8" (call :IPV6_ENABLE & pause & goto DNS_MENU)
if /i "%dchoice%"=="9" (call :NET_STATUS & pause & goto DNS_MENU)
if /i "%dchoice%"=="R" (call :NET_RESET & pause & goto DNS_MENU)
if /i "%dchoice%"=="C" (call :DNS_COMBO & pause & goto DNS_MENU)
if "%dchoice%"=="0" goto MAIN_MENU

echo [!] Lua chon khong hop le.
timeout /t 2 >nul
goto DNS_MENU

:DNS_SET_SILENT
set "D1=%~1"
set "D2=%~2"
for /f "tokens=1,2,3*" %%A in ('netsh interface show interface ^| findstr /i "Connected"') do (
    if not "%%D"=="" (
        netsh interface ip set dns name="%%D" static %D1% primary >nul 2>&1
        if not "%D2%"=="" netsh interface ip add dns name="%%D" %D2% index=2 >nul 2>&1
    )
)
ipconfig /flushdns >nul 2>&1
exit /b

:DNS_SET
set "D1=%~1"
set "D2=%~2"
set "DNAME=%~3"
echo [*] Dang dat DNS %DNAME% (%D1% / %D2%) cho cac card mang dang ket noi...
set "FOUND_NIC=0"
for /f "tokens=1,2,3*" %%A in ('netsh interface show interface ^| findstr /i "Connected"') do (
    if not "%%D"=="" (
        set "FOUND_NIC=1"
        echo     - Ap dung cho: %%D
        netsh interface ip set dns name="%%D" static %D1% primary >nul 2>&1
        if not "%D2%"=="" netsh interface ip add dns name="%%D" %D2% index=2 >nul 2>&1
    )
)
if "%FOUND_NIC%"=="0" (
    echo [!] Khong tim thay card mang nao dang Connected.
) else (
    ipconfig /flushdns >nul 2>&1
    set "AUTO_NET_STATUS=DNS %DNAME% (%D1% / %D2%)"
    echo [OK] Da doi DNS thanh cong va Flush DNS.
    echo [NET] Changed DNS to %DNAME% (%D1% / %D2%) >> "%LOG_FILE%" 2>&1
)
exit /b

:DNS_DHCP
echo [*] Dang khoi phuc DNS mac dinh (DHCP) cho cac card mang dang ket noi...
for /f "tokens=1,2,3*" %%A in ('netsh interface show interface ^| findstr /i "Connected"') do (
    if not "%%D"=="" (
        echo     - Khoi phuc cho: %%D
        netsh interface ip set dns name="%%D" dhcp >nul 2>&1
    )
)
ipconfig /flushdns >nul 2>&1
set "AUTO_NET_STATUS=DNS Mac dinh (DHCP)"
echo [OK] Da khoi phuc DNS DHCP thanh cong.
echo [NET] Restored DNS to DHCP >> "%LOG_FILE%" 2>&1
exit /b

:NET_FLUSH
echo [*] Dang thuc hien Release, Renew IP va Flush DNS...
ipconfig /release >nul 2>&1
ipconfig /renew >nul 2>&1
ipconfig /flushdns
echo [OK] Da hoan tat Flush DNS ^& Renew IP.
echo [NET] Executed Flush DNS & Renew IP >> "%LOG_FILE%" 2>&1
exit /b

:IPV6_DISABLE
echo [*] Dang tat IPv6 qua Registry (DisabledComponents = 0xff)...
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" /v DisabledComponents /t REG_DWORD /d 255 /f >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] Da tat IPv6. Luu y: Can khoi dong lai may de co hieu luc hoan toan.
    echo [NET] Disabled IPv6 (0xff) >> "%LOG_FILE%" 2>&1
) else (
    echo [!] Loi khi ghi Registry.
)
exit /b

:IPV6_ENABLE
echo [*] Dang bat lai IPv6...
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" /v DisabledComponents /f >nul 2>&1
echo [OK] Da xoa cau hinh chan IPv6. Luu y: Can khoi dong lai may de co hieu luc hoan toan.
echo [NET] Enabled IPv6 (deleted DisabledComponents) >> "%LOG_FILE%" 2>&1
exit /b

:NET_STATUS
cls
echo ============================================================
echo                  TRANG THAI MANG HIEN TAI
echo ============================================================
echo --- Card mang dang ket noi ---
netsh interface show interface | findstr /i "Connected"
echo.
echo --- Cau hinh IPv4 ^& DNS ---
ipconfig /all | findstr /i /c:"adapter" /c:"IPv4" /c:"DNS Servers"
echo.
echo --- Trang thai IPv6 (Registry) ---
reg query "HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters" /v DisabledComponents 2>nul || echo     IPv6 dang BAT (Mac dinh - Khong co key DisabledComponents)
echo ============================================================
exit /b

:DNS_COMBO
echo [*] Dang chay Combo 1-Click: Flush DNS + AdGuard + Tat IPv6...
call :NET_FLUSH
call :DNS_SET "94.140.14.14" "94.140.15.15" "AdGuard"
call :IPV6_DISABLE
set "AUTO_NET_STATUS=DNS AdGuard + Da chan IPv6"
echo [OK] Hoan tat Combo 1-Click!
exit /b

:NET_RESET
echo [*] Dang reset Winsock va TCP/IP...
netsh winsock reset
netsh int ip reset
echo [OK] Da reset Winsock ^& TCP/IP. Vui long khoi dong lai may de hoan tat.
echo [NET] Executed netsh winsock reset and int ip reset >> "%LOG_FILE%" 2>&1
exit /b

:ENABLE_NET35
dism /online /get-featureinfo /featurename:NetFx3 2>nul | findstr /i "State : Enabled" >nul 2>&1
if %errorlevel% equ 0 (
    echo [OK] .NET Framework 3.5 da duoc bat san. Bo qua.
    exit /b
)
echo [*] Dang bat .NET Framework 3.5 (NetFx3)...
dism /online /enable-feature /featurename:NetFx3 /all /norestart
if %errorlevel% equ 0 (
    echo [OK] Da bat .NET Framework 3.5 thanh cong.
    echo [SYS] Enabled .NET Framework 3.5 (NetFx3) >> "%LOG_FILE%" 2>&1
) else (
    echo [!] Khong the bat .NET 3.5 tu dong (co the can Windows Update hoac file ISO nguon).
    echo [SYS] Failed to enable .NET 3.5 (errorlevel=%errorlevel%) >> "%LOG_FILE%" 2>&1
)
exit /b

:INSTALL_WINCLEAN_7ZIP
echo.
echo ------------------------------------------------------------
echo Dang cai dat WinClean 7-Zip (%ARCH%)...
echo ------------------------------------------------------------
set "W7Z_EXE=%TEMP%\WinClean7zSetup.exe"
if "%ARCH%"=="64-bit" (
    call :DOWNLOAD_FILE "https://github.com/ThanhNguyenVN93/WinClean-7Zip/releases/download/v1.0.0/WinClean7zSetup-Standalone-x64.exe" "%W7Z_EXE%"
) else (
    call :DOWNLOAD_FILE "https://github.com/ThanhNguyenVN93/WinClean-7Zip/releases/download/v1.0.0/WinClean7zSetup-Standalone-x86.exe" "%W7Z_EXE%"
)
if exist "%W7Z_EXE%" (
    start /wait "" "%W7Z_EXE%" /S
    del /f /q "%W7Z_EXE%" >nul 2>&1
    echo [OK] Hoan tat WinClean 7-Zip.
) else (
    echo [!] Khong tai duoc WinClean 7-Zip.
)
exit /b

:EXIT_SCRIPT
echo Tam biet! - ThanhNguyenVN93
timeout /t 2 >nul
endlocal
exit /b 0
