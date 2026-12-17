@echo off
setlocal
chcp 65001 >nul
title Proyecto Emblema - Jugar
set "emblema_proyecto=%~dp0Codex\EmblemaGodot-Revision"
set "emblema_herramientas=%~dp0Codex\Herramientas\Godot_4.7.2"
if exist "%~dp0project.godot" (
    set "emblema_proyecto=%~dp0."
    set "emblema_herramientas=%~dp0..\Herramientas\Godot_4.7.2"
)
set "emblema_motor=%emblema_herramientas%\Godot_v4.7.2-stable_win64.exe"
set "emblema_consola=%emblema_herramientas%\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%emblema_motor%" goto :sin_motor
if not exist "%emblema_proyecto%\project.godot" goto :sin_proyecto
if exist "%emblema_proyecto%\.godot\revision_en_curso" goto :actualizando
echo Comprobando el inicio de Proyecto Emblema...
powershell -NoProfile -ExecutionPolicy Bypass -File "%emblema_proyecto%\herramientas\verificar_revision.ps1" -Motor "%emblema_consola%" -Proyecto "%emblema_proyecto%"
if errorlevel 1 goto :error_preparacion
if /I "%~1"=="/comprobar" exit /b 0
echo Abriendo el juego...
start "" /D "%emblema_proyecto%" "%emblema_motor%" --path "%emblema_proyecto%" --log-file "%emblema_proyecto%\.godot\juego.log"
exit /b 0
:actualizando
echo Se esta incorporando una revision verificada. Espera unos segundos y vuelve a abrirlo.
goto :error
:sin_motor
echo No se encontro Godot en Codex\Herramientas\Godot_4.7.2.
goto :error
:sin_proyecto
echo No se encontro el proyecto jugable.
goto :error
:error_preparacion
echo El arranque no paso la comprobacion. Revisa .godot\verificacion_arranque.log.
goto :error
:error
echo No se modifico tu partida guardada.
if /I not "%~1"=="/comprobar" pause
exit /b 1
