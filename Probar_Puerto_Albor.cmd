@echo off
chcp 65001 >nul
setlocal
set "MOTOR_ALBOR=%~dp0..\Herramientas\Godot_4.7.2\Godot_v4.7.2-stable_win64.exe"
if not exist "%MOTOR_ALBOR%" (
  echo No se encontro Godot. Importa project.godot y ejecuta la aventura con F5.
  pause
  exit /b 1
)
start "" "%MOTOR_ALBOR%" --path "%~dp0." --script res://herramientas/ensayo_albor_costero.gd
endlocal
