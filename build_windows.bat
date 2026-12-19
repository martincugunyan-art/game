@echo off
chcp 65001 >nul
echo === Сборка игры "Наш дом" для Windows x64 ===
if not exist "build" mkdir build
where godot4 >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    godot4 --headless --export-release "Windows Desktop" "build/NashDom.exe"
    goto done
)
where godot >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    godot --headless --export-release "Windows Desktop" "build/NashDom.exe"
    goto done
)
echo [Ошибка] Godot 4 не найден в PATH.
echo Установите Godot 4.2+ и шаблоны экспорта (Editor -> Manage Export Templates),
echo затем откройте project.godot и нажмите Project -> Export -> Export Project.
pause
exit /b 1

:done
echo Готово! Исполняемый файл сохранён в build\NashDom.exe
pause
