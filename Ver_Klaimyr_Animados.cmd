@echo off
setlocal
chcp 65001 >nul
set "klaimyr_base=%~dp0"
set "klaimyr_proyecto=%~dp0."
set "klaimyr_motor=%~dp0..\Herramientas\Godot_4.7.2\Godot_v4.7.2-stable_win64.exe"
set "klaimyr_consola=%~dp0..\Herramientas\Godot_4.7.2\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%klaimyr_motor%" goto :sin_motor
if not exist "%klaimyr_base%.godot" mkdir "%klaimyr_base%.godot"
"%klaimyr_consola%" --headless --path "%klaimyr_proyecto%" --editor --import --quit --log-file "%klaimyr_base%.godot\klaimyr_animados_preparacion.log" >"%klaimyr_base%.godot\klaimyr_animados_importacion.log" 2>&1
if errorlevel 1 goto :error
findstr /C:"ERROR:" "%klaimyr_base%.godot\klaimyr_animados_importacion.log" >nul
if not errorlevel 1 goto :error
if /I "%~1"=="/comprobar" (
  "%klaimyr_consola%" --headless --path "%klaimyr_proyecto%" res://herramientas/catalogo_klaimyr_animados.tscn --quit-after 5 -- --sin-guardado
  exit /b
)
start "" /D "%klaimyr_proyecto%" "%klaimyr_motor%" --path "%klaimyr_proyecto%" res://herramientas/catalogo_klaimyr_animados.tscn -- --sin-guardado
exit /b 0
:sin_motor
echo No se encontro Godot en Codex\Herramientas\Godot_4.7.2.
exit /b 1
:error
echo No se pudo preparar la galeria. Revisa .godot\klaimyr_animados_importacion.log.
exit /b 1
