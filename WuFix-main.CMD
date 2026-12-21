@echo off
setlocal EnableExtensions
set "WUFIX_VERSION=2027.1"
REM --> ::: sources :::
REM --> how it started -> https://answers.microsoft.com/en-us/windows/forum/all/windows-update-error/1b2ed12d-7758-43f7-9238-412c915fd317
REM --> https://github.com/NicoKnowsTech/NicoKnowsTech/blob/main/NKT_TOOL.bat
REM --> https://github.com/bmrf/tron/blob/master/resources/stage_4_repair/disable_windows_telemetry/purge_windows_10_telemetry.bat
REM --> https://answers.microsoft.com/en-us/windows/forum/all/preparing-windows7-for-windows10-upgrade/eeaab542-a96c-419d-a498-e391344ea9d5
REM --> https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/repair-a-windows-image?view=windows-11
REM --> https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/clean-up-the-winsxs-folder?view=windows-11


REM --> Check for permissions and gain admin privileges.
REM --> net session is a stable admin check on modern Windows and avoids the deprecated/removed WMIC/CACLS paths.
>nul 2>&1 net session

REM --> If error flag set, we do not have admin.
if not "%errorlevel%"=="0" (
    REM --> Retrieve SID value of the current user before UAC elevation, storing it in TXT file.
    for /f "usebackq delims=" %%G in (`powershell.exe -NoProfile -Command "[System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value"`) do (
        > "%~dp0sidtemp.txt" echo %%G
    )
    echo Requesting administrative privileges...
    goto UACPrompt
) else ( goto gotAdmin )

:UACPrompt
REM --> Elevate with PowerShell instead of a generated VBScript: VBScript became a
REM --> feature-on-demand with Windows 11 24H2 and is planned for removal, so the
REM --> old .vbs approach would break self-elevation on future Windows builds.
REM --> The script path is passed via an environment variable so paths containing
REM --> spaces or apostrophes (e.g. C:\Users\O'Brien) cannot break the quoting.
set "WUFIX_SELF=%~f0"
powershell.exe -NoProfile -Command "try { Start-Process -FilePath $env:WUFIX_SELF -Verb RunAs -WorkingDirectory (Split-Path $env:WUFIX_SELF -Parent) -ErrorAction Stop } catch { Write-Host 'Elevation was cancelled or failed.' }"
exit /B

:gotAdmin
pushd "%CD%"
CD /D "%~dp0"
REM -------------------- from this point we are admin --------------------

REM --> Retrieve the original user's SID. If the script was started already elevated,
REM --> sidtemp.txt will not exist, so fall back to the current elevated user.
if exist "%~dp0sidtemp.txt" (
    set /p SID=<"%~dp0sidtemp.txt"
    del "%~dp0sidtemp.txt" 2>nul
) else (
    for /f "usebackq delims=" %%G in (`powershell.exe -NoProfile -Command "[System.Security.Principal.WindowsIdentity]::GetCurrent().User.Value"`) do set "SID=%%G"
)
if not defined SID (
    echo Could not determine the user SID. User-specific tweaks will be skipped where required.
)



REM --> Just go to C: drive, some start cmd in other drives for some reason.
cd C:\

REM ---> checking if the user uses Windows 10 or Windows 11.
for /f "usebackq delims=" %%G in (`powershell.exe -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).Caption"`) do set "OS_NAME=%%G"
echo %OS_NAME% | findstr /i /c:"Windows 11" /c:"Windows 10" > nul
if not "%errorlevel%"=="0" (
    echo Unsupported or unknown OS - %OS_NAME%
    echo Cannot find a supported OS - make a post with a screenshot at https://github.com/rajtsic/WuFix/issues
    echo Press any key to exit.
    pause >nul
    exit /b 1
)
if not "%OS_NAME%"=="%OS_NAME:*Windows 11=%" (
    echo Your operating system is Windows 11
    set "windowsOS=win11"
) else (
    echo Your operating system is Windows 10
    set "windowsOS=win10"
)

REM --> 2027: Windows 10 reached end of support on 14 October 2025 and the consumer
REM --> Extended Security Updates program ended on 13 October 2026, so this machine
REM --> no longer receives security updates. Warn the user, but still allow the run.
if /i "%windowsOS%"=="win10" (
    echo.
    echo WARNING: Windows 10 is end-of-support since 14 October 2025.
    echo Consumer ESU ended 13 October 2026 - it no longer receives security updates.
    echo WuFix will still run, but upgrading to Windows 11 is the only supported path:
    echo https://www.microsoft.com/en-us/windows/end-of-support
    echo.
)


REM --> 2027: run log in ProgramData, deliberately OUTSIDE the temp folders this
REM --> script cleans later in the run - a log in %TEMP% would be deleted mid-run.
REM --> :log appends step markers and :RunLogged tees the full output of the
REM --> long-running repair tools (DISM, SFC, chkdsk) into the same file.
set "WUFIX_LOG=%ProgramData%\WuFix-run.log"
> "%WUFIX_LOG%" echo WuFix run started: %DATE% %TIME%
>> "%WUFIX_LOG%" echo OS: %OS_NAME%
>> "%WUFIX_LOG%" echo Version: %WUFIX_VERSION%

echo WuFix version %WUFIX_VERSION%
echo.
echo DISCLAIMER: This open-source script automates common IT tasks using built-in Windows commands.
echo It does not rely on third-party applications or tools.
echo By using this tool, you accept sole responsibility for any potential damage.
echo If you do not agree, please close this window.


:atYourOwnRisk
set /p user_input=Are you sure you want to Proceed at your own risk? (y/n)
if /i "%user_input%"=="y" (
    echo.
) else if /i "%user_input%"=="n" (
    echo You chose not to continue.
    pause >nul
	exit
) else (
    echo Invalid input, try again.
    echo.
    goto atYourOwnRisk
)


:differentLevels
echo Different types of levels for the script
echo 1. Windows update fix + among other good things.
echo 2. Only Windows update fix script.
echo 3. I wanna decide everything myself
set /p user_input=What will you choose?
if /i "%user_input%"=="1" (
    echo You chose Normal.
    set "user_decision=normal"
    echo.
) else if /i "%user_input%"=="2" (
    echo You chose only wufix.
    set "user_decision=wufix"
    echo.
) else if /i "%user_input%"=="3" (
    echo You chose supersafe.
    echo This does nothing.. for now
    echo choose a other option.
    echo.
    goto differentLevels
    REM---> set "user_decision=supersafe"
) else (
    echo Invalid input, try again.
    echo.
    goto differentLevels
)


>> "%WUFIX_LOG%" echo Mode: %user_decision%

REM --->>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> for all including wufix  <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<


REM --> Enable System Restore on the system drive. WMIC is deprecated/removed on newer Windows 11 builds,
REM --> so use PowerShell cmdlets instead.
echo Checking and enabling System Restore on %SystemDrive%\
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { Enable-ComputerRestore -Drive '%SystemDrive%\' -ErrorAction Stop; Write-Host 'System Restore is enabled or was already enabled.'; exit 0 } catch { Write-Host ('System Restore enable skipped/failed: ' + $_.Exception.Message); exit 0 }"


REM --> Start a restore point using PowerShell. Windows permits only one Checkpoint-Computer restore point per day.
echo Starting a restore point...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { Checkpoint-Computer -Description 'PreWufix' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop; Write-Host 'Restore point created.' } catch { Write-Host ('Restore point skipped/failed: ' + $_.Exception.Message) }"


REM Wait for the restore point to be completed
echo Timer for the restore point to be completed...
for /l %%i in (30,-1,1) do (
    timeout /t 1 >nul
    echo Remaining time: %%i seconds
)
echo Restore may be completed. Proceeding with the script..
call :log "Restore point phase done"


REM --> Stop specified services
call :log "Stopping services"
echo Stopping services...
echo Stopping Background Intelligent Transfer Service (BITS)...
echo y|net stop bits

echo Stopping Windows Update Service...
echo y|net stop wuauserv

echo Stopping Windows Installer Service...
echo y|net stop msiserver

echo Stopping Cryptographic Services...
echo y|net stop cryptsvc

echo Stopping Application Identity Service...
echo y|net stop appidsvc
echo Services stopped successfully.


REM --> Reset Winsock configuration to default settings
echo Resetting Winsock configuration to default settings...
netsh winsock reset
netsh winsock reset proxy
echo Winsock configuration has been reset to default settings.
call :log "Winsock reset done"


REM --> Set the startup type as automatic for the services: trustedinstaller, wuauserv,bits and cryptsvc
echo Setting the startup type of services as automatic...
set "services=trustedinstaller wuauserv bits cryptsvc"

REM --> Check and set startup type for each service
for %%s in (%services%) do (
    sc qc %%s >nul 2>&1
    if errorlevel 1 (
        echo Service %%s not found; skipping.
    ) else (
        sc qc %%s | findstr "START_TYPE" | findstr /i "AUTO" > nul
        if errorlevel 1 (
            sc config %%s start= auto
            echo Startup type for %%s service set to automatic.
        ) else (
            echo Startup type for %%s service is already set to automatic.
        )
    )
)
echo Startup type set as automatic for the services.
call :log "Service startup types set to automatic"

REM ---> if user choose only wufix, we will jump over to only wufix part.
if /i "%user_decision%"=="wufix" (
    goto wuFixOnly
)

REM --->>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> works on windows 10 and windows 11 <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
REM ---> everything is tested in windows 10 and windows 11 - 2023-09-29

REM --> Stop Xbox services and set their startup type to "demand"
echo Stopping Xbox services and setting startup type...
sc qc XblAuthManager | findstr "STATE" | findstr "RUNNING" && sc stop XblAuthManager
sc qc XblGameSave | findstr "STATE" | findstr "RUNNING" && sc stop XblGameSave
sc qc XboxNetApiSvc | findstr "STATE" | findstr "RUNNING" && sc stop XboxNetApiSvc
sc qc XboxGipSvc | findstr "STATE" | findstr "RUNNING" && sc stop XboxGipSvc
sc qc xbgm | findstr "STATE" | findstr "RUNNING" && sc stop xbgm
echo Stop Xbox services - Done...

REM --> Set the startup type as automatic for the services: XblAuthManager, XblGameSave, XboxNetApiSvc, XboxGipSvc and xbgm
echo Setting the startup type of services as demand...
set "services=XblAuthManager XblGameSave XboxNetApiSvc XboxGipSvc xbgm"

REM --> Check and set startup type for each service
for %%s in (%services%) do (
    sc qc %%s >nul 2>&1
    if errorlevel 1 (
        echo Service %%s not found; skipping.
    ) else (
        sc qc %%s | findstr "START_TYPE" | findstr /i "DEMAND" > nul
        if errorlevel 1 (
            sc config %%s start= demand
            echo Startup type for %%s service set to demand.
        ) else (
            echo Startup type for %%s service is already set to demand.
        )
    )
)
echo Startup type set as demand for the services.


REM -->	Disable Cortana globally
echo Disabling Cortana globally...
REM --> Disable Cortana
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowCortana" /t REG_DWORD /d "0" /f

REM --> Disable Cortana above lock screen
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowCortanaAboveLock" /t REG_DWORD /d "0" /f

REM --> Disable search using location
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "AllowSearchToUseLocation" /t REG_DWORD /d "0" /f
echo Cortana has been disabled globally.


REM --> Activate a high-performance power plan. The old code duplicated the built-in
REM --> High Performance scheme but then activated and renamed the built-in GUID
REM --> instead of the duplicate, which orphaned the copy and renamed a built-in
REM --> scheme. Now: activate the built-in scheme when present; otherwise duplicate
REM --> it, rename the copy to "Big Performance" and activate that.
powershell.exe -NoProfile -Command "$b='8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'; if(-not (powercfg /list | Select-String -SimpleMatch $b)){ $o=(powercfg -duplicatescheme $b | Out-String); $g=[regex]::Matches($o,'[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}') | Where-Object { $_.Value -ne $b } | Select-Object -First 1; if($g){ $b=$g.Value; powercfg -changename $b 'Big Performance'; powercfg -setactive $b; Write-Host 'Created power scheme Big Performance and set it active.' } else { Write-Host 'Could not duplicate the High Performance power scheme; keeping the current plan.' } } else { powercfg -setactive $b; Write-Host 'Set the built-in High Performance power scheme active.' }"

REM --> Add registry values to enable Processor Performance Boost Mode - some computer is not compatible with this, and will not enable this.
echo Adding registry values enable Processor Performance Boost Mode...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\be337238-0d82-4146-a960-4f3749d470c7" /v "BoostState" /t REG_DWORD /d 1 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\be337238-0d82-4146-a960-4f3749d470c7" /v "BoostValue" /t REG_DWORD /d 0x3 /f

REM --> Add registry values to see minimum and maximum processor states - some computer is not compatible with this, and will not enable this.
echo Adding registry values for minimum and maximum processor states...

reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\893dee8e-2bef-41e0-89c6-b55d0929964c" /v Attributes /t REG_DWORD /d 2 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\bc5038f7-23e0-4960-96da-33abaf5935ec" /v Attributes /t REG_DWORD /d 2 /f

REM ---> Set the current power scheme to the minimum processor state to 100% (plugged in) - some computer is not compatible with this, and will not enable this.
powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMIN 100

REM ---> Set the current power scheme to the maximum processor state to 100% (plugged in) - some computer is not compatible with this, and will not enable this.
powercfg -setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 100

REM --> Configure hard drive turn off time
powercfg -change -disk-timeout-ac 20
powercfg -change -disk-timeout-dc 1

REM --> Configure sleep time
powercfg -change -standby-timeout-ac 60
powercfg -change -standby-timeout-dc 30

REM --> Configure display turn off time
powercfg -change -monitor-timeout-ac 45
powercfg -change -monitor-timeout-dc 30

Powercfg -setactive SCHEME_CURRENT
echo Registry values added and current power scheme updated.

REM --> Disable Fastboot
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 0 /f


REM --> want to set system propterties performance options to optimal
REM --> however, it doesn't i disable the following
REM --> Disable animation windows when minimising/maximising
REM --> Disable animate taskbar
REM --> Disable peak.
echo making performance changes to visual effects
reg add "HKEY_USERS\%SID%\Control Panel\Desktop" /v UserPreferencesMask /t REG_BINARY /d 9032078010000000 /f
echo Registry values changed.

REM -->  set visual effect to custom
echo Setting visual effects to Custom
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 3 /f


REM ---> Check if New Microsoft Teams is running
:checkNewTeams
tasklist /fi "imagename eq ms-teams.exe" 2>NUL | find /i /n "ms-teams.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo New Microsoft Teams is running.
    echo Exiting New Microsoft Teams.
    REM ---> Terminate New Microsoft Teams
    taskkill /f /im "ms-teams.exe"
    goto checkNewTeams
)
echo Microsoft New Teams is not running.

REM ---> 2027: the old Microsoft Teams client (Teams.exe) was retired by Microsoft
REM ---> in July 2024, so its kill-loop has been removed. Only the new Teams client
REM ---> (ms-teams.exe) is handled above.


REM ---> Deleting Teams cache
echo Deleting Teams cache
del /s /f /q "%appdata%\Microsoft\Teams\*.*" 2> nul
rmdir /s /q "%appdata%\Microsoft\Teams" 2> nul
echo Teams cache deleted...


REM ---> Deleting Outlook cache
echo Deleting Outlook cache
del /s /f /q "%localappdata%\Microsoft\Outlook\RoamCache\*.*" 2> nul
rmdir /s /q "%localappdata%\Microsoft\Outlook\RoamCache" 2> nul
echo Outlook cache deleted...


REM ---> try to update office if possible
REM --> 2027: guard the call - OfficeC2RClient.exe does not exist on machines
REM --> without Click-to-Run Office, and the old code failed with a confusing error.
set "C2R_CLIENT=C:\Program Files\Common Files\microsoft shared\ClickToRun\OfficeC2RClient.exe"
if exist "%C2R_CLIENT%" (
    "%C2R_CLIENT%" /update user
) else (
    echo Office Click-to-Run client not found; skipping Office update.
)


REM --> Enable, use printscreen to open snipping tool
reg add "HKEY_USERS\%SID%\Control Panel\Keyboard" /v "PrintScreenKeyForSnippingEnabled" /t REG_DWORD /d 1 /f


REM --> Add DWORD value 01 to enable Storage Sense
echo Enabling Storage Sense
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" /v 01 /t REG_DWORD /d 1 /f

echo Run storage sense every week
REM --> Add DWORD value 07 to run Storage Sense every week
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" /v 2048 /t REG_DWORD /d 7 /f

REM --> Add DWORD value 01 to enable Delete temporary files
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" /v 04 /t REG_DWORD /d 1 /f

REM --> Add DWORD value 01 to enable Delete files in recycle bin
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" /v 08 /t REG_DWORD /d 1 /f

echo Set storagesense to empty recycle bin every 60days
REM --> Add DWORD value 256 to empty recycle bin every 60 days
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" /v 256 /t REG_DWORD /d 0x3c /f

echo Set storage sense never delete downloads
REM --> Add DWORD value 32 to never delete downloads
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" /v 32 /t REG_DWORD /d 1 /f

REM --> Add DWORD value 60 to never delete downloads
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" /v 512 /t REG_DWORD /d 60 /f

REM --> Add DWORD value 1 to run Storage Sense
reg add "HKEY_USERS\%SID%\Software\Microsoft\Windows\CurrentVersion\StorageSense\Parameters\StoragePolicy" /v 1024 /t REG_DWORD /d 1 /f

echo Registry values added


REM --->if /i "%windowsOS%"=="win11" (
REM --->    goto win11
REM --->)
REM ---> ready to use if if we find problems with win 11

REM --->if /i "%windowsOS%"=="win10" (
REM --->    goto win10
REM --->)
REM ---> ready to use if if we find problems with win 10

REM --->>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> for windows 11 only <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<


REM --->>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> for windows 10 only <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<



REM --->>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> WuFix only from here <<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
:wuFixOnly

REM --> Remove Temporary Files
REM --> Deletes temporary files from the Windows system directories
REM --> Cleans up the Windows temp folder, prefetch files, and user temp folder
call :log "Cleaning temporary files"
echo Starting to clean Temporary file from Windws system directories...
echo.
del /s /f /q "%SystemRoot%\Temp\*.*" 2> nul
rd /s /q "%SystemRoot%\Temp" 2> nul
md "%SystemRoot%\Temp" 2> nul
del /s /f /q "%SystemRoot%\Prefetch\*.*" 2> nul
del /s /f /q "%temp%\*.*" 2> nul
rd /s /q "%temp%" 2> nul
md "%temp%" 2> nul
rd /s /q "%SystemRoot%\tmp" 2> nul
md "%SystemRoot%\tmp" 2> nul
rd /s /q "%SystemRoot%\spool\printers" 2> nul
REM --> 2027: removed dead cleanup paths from the Windows 3.x/XP era
REM --> (WIN386.SWP, windows\history, cookies, recent, ff*.tmp), the redundant
REM --> 8.3-name duplicates of the temp folders, and the no-op del-on-directory calls.
echo.
echo Temporary files removed.


REM --> Delete and reset Windows Update policies
call :log "Resetting Windows Update policies"
echo Deleting and resetting Windows Update policies...
reg delete "HKCU\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /f 2>nul
reg delete "HKEY_USERS\%SID%\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /f 2>nul
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /f 2>nul
reg delete "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\WindowsUpdate" /f 2>nul
reg delete "HKEY_USERS\%SID%\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\WindowsUpdate" /f 2>nul
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\WindowsUpdate" /f 2>nul
echo Windows Update policies have been deleted and reset.


REM --> Delete BITS cache
echo Deleting BITS cache...
del /s /q /f "%ALLUSERSPROFILE%\Application Data\Microsoft\Network\Downloader\qmgr*.dat"
del /s /q /f "%ALLUSERSPROFILE%\Microsoft\Network\Downloader\qmgr*.dat"
echo BITS cache has been deleted.


REM --> Clear Windows Update cache by renaming files and folders
call :log "Clearing BITS and Windows Update caches"
echo Clearing Windows Update cache...
call :SafeRename "%SYSTEMROOT%\winsxs\pending.xml"
call :SafeRename "%SYSTEMROOT%\SoftwareDistribution"
call :SafeRename "%SYSTEMROOT%\System32\catroot2"
call :SafeRename "%SYSTEMROOT%\WindowsUpdate.log"
echo Windows Update cache has been cleared.


REM --> Reset the BITS service and the Windows Update service to the default security descriptor
echo Resetting the BITS service and the Windows Update service to the default security descriptor...
sc.exe sdset bits D:(A;CI;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;SY)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCLCSWLOCRRC;;;IU)(A;;CCLCSWLOCRRC;;;SU)
sc.exe sdset wuauserv D:(A;;CCLCSWRPLORC;;;AU)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;BA)(A;;CCDCLCSWRPWPDTLOCRSDRCWDWO;;;SY)
echo BITS service and Windows Update service have been reset to the default security descriptor.


REM --> 2027: the Windows 7-era "register DLL files" block has been removed. Most of
REM --> the listed DLLs no longer exist on Windows 10/11, and regsvr32 /s failed
REM --> silently on missing files while the script still reported success. The DISM
REM --> /RestoreHealth and SFC /SCANNOW steps below are the supported repair path.


REM --> Starting Automating Disk Cleanup tool in Windows
call :log "Running Disk Cleanup (cleanmgr)"
start cmd /k "cleanmgr.exe /d C: /verylowdisk && exit"


REM --> Update Windows Update policy
call :log "Refreshing group policy (gpupdate)"
echo Updating Windows Update policy...
echo If stuck on "Updating policy..." for more than 10 minutes, press Ctrl + C once to keep it going.
echo n|gpupdate /force
echo Windows Update policy has been updated.


REM --> Perform system cleanup and health checks
echo Performing system cleanup and health checks...
call :log "Cleaning up unused driver packages"
echo Cleaning up unused drivers...
rundll32.exe pnpclean.dll,RunDLL_PnpClean /DRIVERS /MAXCLEAN

call :log "DISM: scanning the system image"
echo Scanning the system image for health issues...
call :RunLogged Dism /Online /Cleanup-Image /ScanHealth
call :RunLogged Dism /Online /Cleanup-Image /CheckHealth

call :log "DISM: restoring the system image"
echo Restoring the system image to a healthy state...
call :RunLogged Dism /Online /Cleanup-Image /RestoreHealth

call :log "DISM: component cleanup"
echo Starting component cleanup...
call :RunLogged Dism /Online /Cleanup-Image /StartComponentCleanup

call :log "SFC: scanning system files"
echo Scanning system files for integrity violations...
call :RunLogged Sfc /SCANNOW
echo System cleanup and health checks have been completed.

REM --> 2027: use the online /scan instead of /r. /r forces a full offline surface
REM --> scan that is slow and adds unnecessary wear on SSD/NVMe system drives.
REM --> /scan checks the file system while the volume stays online and repairs what
REM --> it can online. Defects that need offline repair are captured in the run log
REM --> and explicitly queued for the reboot this script performs anyway, by
REM --> scheduling a boot-time /spotfix pass (a quick no-op on a healthy volume).
call :log "CHKDSK: online scan of %SystemDrive%"
echo Initiating online disk check (CHKDSK /scan)...
call :RunLogged chkdsk %SystemDrive% /scan
echo Scheduling boot-time disk repair (chkdsk /spotfix) for the upcoming reboot...
echo y|chkdsk %SystemDrive% /spotfix
echo Disk check (CHKDSK /scan) has been completed; /spotfix scheduled at reboot.

REM --> Start specified services
echo Starting services...
net start bits
net start wuauserv
net start msiserver
net start cryptsvc
net start appidsvc

REM --> Restarts computer
call :log "All tasks completed - rebooting"
echo Task completed successfully! - Press any key to reboot
pause >nul
shutdown /r /t 00
exit /b 0

:SafeRename
set "target=%~1"
set "backup=%target%.bak"
if exist "%backup%\" rd /s /q "%backup%" 2>nul
if exist "%backup%" del /f /q "%backup%" 2>nul
if exist "%target%\" (
    ren "%target%" "%~nx1.bak" 2>nul && echo Renamed %target% to %~nx1.bak
    exit /b 0
)
if exist "%target%" (
    ren "%target%" "%~nx1.bak" 2>nul && echo Renamed %target% to %~nx1.bak
    exit /b 0
)
echo %target% not found; skipping.
exit /b 0

REM --> :log "message" - print a step marker to the console and append it to the run log.
:log
echo %~1
>> "%WUFIX_LOG%" echo [%DATE% %TIME%] %~1
exit /b 0

REM --> :RunLogged <command ...> - run a command and tee its output into the run log,
REM --> so the console still shows progress while a full transcript is kept.
:RunLogged
REM --> The log path travels via the environment variable, not interpolation:
REM --> a %TEMP% path containing an apostrophe (C:\Users\O'Brien\...) would
REM --> otherwise terminate the PowerShell single-quoted literal and break the run.
powershell.exe -NoProfile -Command "%* 2>&1 | Tee-Object -FilePath $env:WUFIX_LOG -Append"
exit /b 0
