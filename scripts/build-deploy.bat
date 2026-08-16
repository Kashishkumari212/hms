@echo off
REM Compile + deploy HMS to local Tomcat 10 (no Maven needed).
REM Usage: scripts\build-deploy.bat  [add -RestartTomcat to restart Tomcat]
powershell -ExecutionPolicy Bypass -File "%~dp0build-deploy.ps1" %*
pause
