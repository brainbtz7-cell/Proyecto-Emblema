@echo off
setlocal
chcp 65001 >nul
set "emblema_proyecto=%~dp0."
set "emblema_motor=%~dp0..\Herramientas\Godot_4.7.2"
set "emblema_registros=%~dp0..\MuestraRiscabruna"
if not exist "%emblema_registros%" mkdir "%emblema_registros%"
for %%I in ("%emblema_registros%\perfil") do set "APPDATA=%%~fI"
if not exist "%APPDATA%" mkdir "%APPDATA%"
"%emblema_motor%\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%emblema_proyecto%" --editor --import --quit >"%emblema_registros%\importacion.log" 2>&1
if errorlevel 1 goto :error
findstr /C:"ERROR:" "%emblema_registros%\importacion.log" >nul
if not errorlevel 1 goto :error
if /I "%~1"=="/comprobar" goto :comprobar
start "" /D "%emblema_proyecto%" "%emblema_motor%\Godot_v4.7.2-stable_win64.exe" --path "%emblema_proyecto%" --windowed --resolution 1440x900 res://herramientas/muestra_riscabruna/muestra_riscabruna.tscn -- --sin-guardado
exit /b 0
:comprobar
"%emblema_motor%\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%emblema_proyecto%" --quit-after 8 res://herramientas/muestra_riscabruna/muestra_riscabruna.tscn -- --sin-guardado >"%emblema_registros%\comprobacion.log" 2>&1
if errorlevel 1 goto :error
findstr /C:"ERROR:" "%emblema_registros%\comprobacion.log" >nul
if not errorlevel 1 goto :error
echo Fachadas importadas y muestra abierta sin ventana ni partida personal.
exit /b 0
:error
echo No se pudo preparar la muestra. Revisar los registros en Codex\MuestraRiscabruna.
if /I not "%~1"=="/comprobar" pause
exit /b 1
