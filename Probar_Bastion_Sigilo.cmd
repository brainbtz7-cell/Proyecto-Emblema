@echo off
chcp 65001 >nul
setlocal
set "MOTOR_ENSAYO=%~dp0..\Herramientas\Godot_4.7.2\Godot_v4.7.2-stable_win64.exe"
if not exist "%MOTOR_ENSAYO%" (
  echo No se encontró Godot en la carpeta Herramientas.
  echo Abrí el proyecto y ejecutá herramientas/ensayo_bastion_sigilo.gd con Godot.
  pause
  exit /b 1
)
start "" "%MOTOR_ENSAYO%" --path "%~dp0." --script res://herramientas/ensayo_bastion_sigilo.gd
endlocal
