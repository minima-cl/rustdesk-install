@echo off
rem Preuzima install-rustdesk.ps1 sa GitHuba i pokrece ga kao Administrator.
set "URL=https://raw.githubusercontent.com/gramoceljimustafa-ops/rustdesk-install/main/install-rustdesk.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -UseBasicParsing '%URL%' -OutFile \"$env:TEMP\install-rustdesk.ps1\"; Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File',\"$env:TEMP\install-rustdesk.ps1\""
