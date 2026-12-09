@echo off
setlocal
chcp 65001 >nul
set "emblema_proyecto=%~dp0."
set "emblema_motor=%~dp0..\Herramientas\Godot_4.7.2"
set "emblema_registros=%~dp0..\EnsayoSicario"
if not exist "%emblema_registros%" mkdir "%emblema_registros%"
for %%I in ("%emblema_registros%\perfil") do set "APPDATA=%%~fI"
if not exist "%APPDATA%" mkdir "%APPDATA%"
if not exist "%emblema_motor%\Godot_v4.7.2-stable_win64.exe" goto :error
if not exist "%emblema_motor%\Godot_v4.7.2-stable_win64_console.exe" goto :error
echo Preparando el encuentro con una partida separada...
"%emblema_motor%\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%emblema_proyecto%" --editor --import --quit >"%emblema_registros%\importacion.log" 2>&1
if errorlevel 1 goto :error
findstr /C:"ERROR:" "%emblema_registros%\importacion.log" >nul
if not errorlevel 1 goto :error
if /I "%~1"=="/comprobar" goto :comprobar
start "" /D "%emblema_proyecto%" "%emblema_motor%\Godot_v4.7.2-stable_win64.exe" --path "%emblema_proyecto%" --windowed --resolution 1440x900 --log-file "%emblema_registros%\juego.log" --script res://herramientas/ensayo_sicario_buitre.gd
exit /b 0
:comprobar
"%emblema_motor%\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%emblema_proyecto%" --script res://herramientas/ensayo_sicario_buitre.gd -- --verificar >"%emblema_registros%\comprobacion.log" 2>&1
if errorlevel 1 goto :error
findstr /C:"ERROR:" "%emblema_registros%\comprobacion.log" >nul
if not errorlevel 1 goto :error
findstr /C:"ENSAYO_SICARIO_ARRANQUE: true" "%emblema_registros%\comprobacion.log" >nul
if errorlevel 1 goto :error
echo Sicario verificado en la aventura real. La partida habitual esta separada.
exit /b 0
:error
echo No se pudo preparar la prueba. Revisar Codex\EnsayoSicario.
if /I not "%~1"=="/comprobar" pause
exit /b 1
