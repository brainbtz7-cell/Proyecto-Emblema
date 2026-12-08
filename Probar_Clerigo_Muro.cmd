@echo off
setlocal
chcp 65001 >nul
title Proyecto Emblema - Prueba de Clerigo Muro
set "emblema_proyecto=%~dp0."
set "emblema_herramientas=%~dp0..\Herramientas\Godot_4.7.2"
set "emblema_motor=%emblema_herramientas%\Godot_v4.7.2-stable_win64.exe"
set "emblema_consola=%emblema_herramientas%\Godot_v4.7.2-stable_win64_console.exe"
for %%I in ("%~dp0..\PerfilesPrueba\ClerigoMuro") do set "APPDATA=%%~fI"
if not exist "%APPDATA%" mkdir "%APPDATA%"
if not exist "%APPDATA%\Godot\app_userdata\Proyecto Emblema" mkdir "%APPDATA%\Godot\app_userdata\Proyecto Emblema"
if not exist "%emblema_motor%" goto :sin_motor
echo Preparando la prueba con partida separada...
"%emblema_consola%" --headless --path "%emblema_proyecto%" --editor --import --quit >"%APPDATA%\preparacion.log" 2>&1
if errorlevel 1 goto :error_preparacion
findstr /C:"ERROR:" "%APPDATA%\preparacion.log" >nul
if not errorlevel 1 goto :error_preparacion
if /I "%~1"=="/comprobar" goto :comprobar
echo En el menu, elegi Nueva partida. Clerigo Muro ya esta seleccionado.
start "" /D "%emblema_proyecto%" "%emblema_motor%" --path "%emblema_proyecto%" --log-file "%APPDATA%\juego.log" -- --clerigo-muro
exit /b 0
:comprobar
"%emblema_consola%" --headless --path "%emblema_proyecto%" --quit-after 5 -- --clerigo-muro >"%APPDATA%\comprobacion.log" 2>&1
if errorlevel 1 exit /b 1
findstr /C:"ERROR:" "%APPDATA%\comprobacion.log" >nul
if not errorlevel 1 exit /b 1
echo Prueba preparada correctamente. La partida habitual esta separada.
exit /b 0
:sin_motor
echo No se encontro Godot en Codex\Herramientas\Godot_4.7.2.
if /I not "%~1"=="/comprobar" pause
exit /b 1
:error_preparacion
echo No se pudieron preparar los recursos. Revisa "%APPDATA%\preparacion.log".
if /I not "%~1"=="/comprobar" pause
exit /b 1
