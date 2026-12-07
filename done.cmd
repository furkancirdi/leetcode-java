@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\done.ps1" %*
