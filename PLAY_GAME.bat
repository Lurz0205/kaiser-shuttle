@echo off
setlocal enabledelayedexpansion
title Anime Badminton: The Spike Edition
cd /d "%~dp0"

echo ==============================================================
echo    ANIME BADMINTON: THE SPIKE x BADMINTON LEAGUE
echo ==============================================================
echo  Phim dieu khien:
echo    [A / D]       : Di chuyen Tien / Lui (Tuan 2D theo bo phap cau long)
echo    [Space / W]   : Bat nhay cao dap cau (The Spike Jump)
echo    [J]           : Bo nho sat luoi (Drop Shot mien man luot tren luoi)
echo    [K]           : Phong cau cao sau cuoi san (Clear / Underhand Lift)
echo    [L / Enter]   : BOOM SMASH (Dap cau uy luc khi tren khong)
echo    [R]           : Reset van dau (0 - 0)
echo ==============================================================
echo.
echo Dang khoi dong Godot Engine 4...

"C:\Users\sieut\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Cua so game da dung voi ma: %ERRORLEVEL%
    pause
)
