@echo off
chcp 65001 >nul
start "" "%~dp0NashDom.exe" --rendering-driver opengl3
