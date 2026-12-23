@echo off
setlocal
set "PROYECTO=C:\Users\Emi\.codex\worktrees\ajustes-companeros\EmblemaGodot-Revision"
set "MOTOR=C:\Users\Emi\Desktop\Emblema\Codex\Herramientas\Godot_4.7.2\Godot_v4.7.2-stable_win64.exe"
set "PERFIL=C:\Users\Emi\Desktop\Emblema\Codex\Revisiones\Kharzun\perfil_jugable"
if not exist "%PROYECTO%\mundo\kharzun\kharzun.tscn" (
  echo No se encontro la copia de Kharzun.
  pause
  exit /b 1
)
if not exist "%MOTOR%" (
  echo No se encontro Godot.
  pause
  exit /b 1
)
if exist "%PROYECTO%\.godot\revision_kharzun_en_curso" (
  echo Kharzun esta en revision. Volve a intentar cuando termine.
  pause
  exit /b 1
)
if not exist "%PERFIL%" mkdir "%PERFIL%"
set "APPDATA=%PERFIL%"
set "LOCALAPPDATA=%PERFIL%"
start "Kharzun - copia aislada" /D "%PROYECTO%" "%MOTOR%" --path "%PROYECTO%"
endlocal
