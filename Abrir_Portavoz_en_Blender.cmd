@echo off
setlocal
set "bandido_blender=C:\Program Files\Blender Foundation\Blender 5.2\blender.exe"
set "bandido_modelo=%~dp0arte_fuente\estudios_klaimyr\catalogo\portavoz_klaimyr\portavoz_klaimyr.blend"
if not exist "%bandido_blender%" goto :falta_blender
if not exist "%bandido_modelo%" goto :falta_modelo
start "" "%bandido_blender%" "%bandido_modelo%"
exit /b 0
:falta_blender
echo No se encontro Blender 5.2. Abri el archivo .blend manualmente con Blender.
exit /b 1
:falta_modelo
echo No se encontro el archivo nativo del estudio.
exit /b 1
