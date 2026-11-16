@echo off
cd /d "%~dp0"
schtasks /run /tn "TOTP Server" >nul 2>&1
start "" http://127.0.0.1/
