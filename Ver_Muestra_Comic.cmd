@echo off
setlocal
chcp 65001 >nul
set "emblema_proyecto=%~dp0."
set "emblema_herramientas=%~dp0..\Herramientas\Godot_4.7.2"
set "emblema_registros=%~dp0..\MuestraComic20261209"
if not exist "%emblema_registros%" mkdir "%emblema_registros%"
for %%I in ("%emblema_registros%\perfil") do set "APPDATA=%%~fI"
if not exist "%APPDATA%\Godot\app_userdata\Proyecto Emblema" mkdir "%APPDATA%\Godot\app_userdata\Proyecto Emblema"
"%emblema_herramientas%\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%emblema_proyecto%" --editor --import --quit >"%emblema_registros%\importacion.log" 2>&1
if errorlevel 1 goto :error
findstr /C:"ERROR:" "%emblema_registros%\importacion.log" >nul
if not errorlevel 1 goto :error
if /I "%~1"=="/comprobar" goto :comprobar
start "" /D "%emblema_proyecto%" "%emblema_herramientas%\Godot_v4.7.2-stable_win64.exe" --path "%emblema_proyecto%" --windowed --resolution 1440x900 res://herramientas/muestra_comic/muestra_comic.tscn -- --sin-guardado
exit /b 0
:comprobar
"%emblema_herramientas%\Godot_v4.7.2-stable_win64_console.exe" --headless --path "%emblema_proyecto%" -s herramientas/prueba_muestra_comic.gd >"%emblema_registros%\prueba.log" 2>&1
if errorlevel 1 goto :error
findstr /C:"ERROR:" "%emblema_registros%\prueba.log" >nul
if not errorlevel 1 goto :error
echo Muestra de comic verificada sin ventana ni partida personal.
exit /b 0
:error
echo No se pudo preparar la muestra. Revisa Codex\MuestraComic20261209.
if /I not "%~1"=="/comprobar" pause
exit /b 1
