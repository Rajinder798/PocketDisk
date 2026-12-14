@echo off
net session >nul 2>&1
if errorlevel 1 (
    echo Right-click this file and choose "Run as administrator".
    pause
    exit /b 1
)

echo Close games and apps using the phone disk first.
pause

powershell -NoProfile -Command "$ErrorActionPreference='Stop'; try { Disconnect-IscsiTarget -NodeAddress 'iqn.2026-12.local.phonedisk:disk0' -Confirm:$false; Write-Host 'Safe. Now press CTRL + c in Termux and unplug.' } catch { Write-Host 'NOT disconnected. Keep the phone plugged in.'; Write-Host $_ }"
pause
