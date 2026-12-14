@echo off
net session >nul 2>&1
if errorlevel 1 (
    echo Right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

echo Turn on USB tethering on the phone.
echo The phone IP is the Default Gateway of the phone's adapter below:
echo.
ipconfig | findstr /c:"adapter" /c:"Default Gateway"
echo.
set /p PHONE_IP=Type the phone IP:
echo.
echo In Termux run:  bash ~/pocketdisk/start.sh %PHONE_IP%
echo Wait for "Running", then
pause

powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $iqn='iqn.2026-12.local.phonedisk:disk0'; Start-Service MSiSCSI; if (-not (Get-IscsiSession | Where-Object TargetNodeAddress -eq $iqn)) { Remove-IscsiTargetPortal -TargetPortalAddress $env:PHONE_IP -Confirm:$false -ErrorAction SilentlyContinue; New-IscsiTargetPortal -TargetPortalAddress $env:PHONE_IP | Out-Null; Connect-IscsiTarget -NodeAddress $iqn -TargetPortalAddress $env:PHONE_IP | Out-Null }; Start-Sleep -Seconds 5; Update-HostStorageCache; Get-IscsiSession | Where-Object TargetNodeAddress -eq $iqn | Get-Disk | Get-Partition | Where-Object DriveLetter | Get-Volume | Format-Table DriveLetter, FileSystemLabel, SizeRemaining"
pause
