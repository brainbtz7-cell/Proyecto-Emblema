@echo off
chcp 65001 >nul
setlocal
set "MOTOR_JUNCO=%~dp0..\Herramientas\Godot_4.7.2\Godot_v4.7.2-stable_win64.exe"
if not exist "%MOTOR_JUNCO%" (
  echo No se encontro Godot. Importa project.godot y abre mundo/junco_muestra/Junco_Etapa1_Muestra.tscn con F6.
  pause
  exit /b 1
)
start "" "%MOTOR_JUNCO%" --path "%~dp0." --script res://herramientas/ensayo_junco_muestra.gd
endlocal
