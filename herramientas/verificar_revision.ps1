param(
    [Parameter(Mandatory=$true)][string]$Motor,
    [string]$Proyecto='' ,
    [string]$Registro='',
    [string]$Script='',
    [string]$Marca='',
    [ValidateRange(60,120000)][int]$LimiteCuadros=2400
)
$ErrorActionPreference='Stop'
if (!$Proyecto) { $Proyecto=Split-Path $PSScriptRoot -Parent }
if (!$Registro) { $Registro=Join-Path $Proyecto '.godot/verificacion_arranque.log' }
$revisionAppData=$env:APPDATA
$revisionLocalData=$env:LOCALAPPDATA
$perfilRevision=Join-Path ([IO.Path]::GetTempPath()) ('EmblemaRevision_'+[guid]::NewGuid().ToString('N'))
try {
    if (!(Test-Path -LiteralPath $Motor)) { throw 'No se encontró el motor del juego.' }
    New-Item -ItemType Directory -Force -Path (Split-Path $Registro -Parent),$perfilRevision | Out-Null
    $env:APPDATA=$perfilRevision
    $env:LOCALAPPDATA=$perfilRevision
    $argumentosRevision=@('--headless','--path',$Proyecto)
    if ($Script) { $argumentosRevision+=@('--script',$Script,'--quit-after',[string]$LimiteCuadros) }
    else { $argumentosRevision+=@('--quit-after','60') }
    $inicioRevision=New-Object System.Diagnostics.ProcessStartInfo
    $inicioRevision.FileName=$Motor
    $inicioRevision.Arguments=($argumentosRevision | ForEach-Object { '"'+$_.Replace('"','\"')+'"' }) -join ' '
    $inicioRevision.UseShellExecute=$false
    $inicioRevision.CreateNoWindow=$true
    $inicioRevision.RedirectStandardOutput=$true
    $inicioRevision.RedirectStandardError=$true
    $procesoRevision=New-Object System.Diagnostics.Process
    $procesoRevision.StartInfo=$inicioRevision
    [void]$procesoRevision.Start()
    $stdoutRevision=$procesoRevision.StandardOutput.ReadToEndAsync()
    $stderrRevision=$procesoRevision.StandardError.ReadToEndAsync()
    $procesoRevision.WaitForExit()
    [IO.File]::WriteAllText($Registro,$stdoutRevision.Result+[Environment]::NewLine+$stderrRevision.Result)
    $salidaRevision=$procesoRevision.ExitCode
    $procesoRevision.Dispose()
    $textoRevision=Get-Content -LiteralPath $Registro -Raw
    $erroresRevision=@(Get-Content -LiteralPath $Registro | Where-Object {
        ($_ -match 'SCRIPT ERROR:|ERROR:|WARNING:|= false|fallos=[1-9]|; [1-9][0-9]* fallos') -and
        ($_ -notmatch '^ERROR: Failed to read the root certificate store\.$')
    })
    if ($salidaRevision -ne 0 -or $erroresRevision.Count -gt 0 -or ($Marca -and !$textoRevision.Contains($Marca))) {
        Write-Host 'La revisión no pasó. Se conserva la versión jugable anterior.'
        $erroresRevision | Select-Object -First 8 | ForEach-Object { Write-Host $_ }
        Write-Host ('Registro: '+$Registro)
        exit 1
    }
    Write-Host 'Revisión correcta: sin errores ni avisos del motor, con perfil de prueba independiente.'
    exit 0
} finally {
    $env:APPDATA=$revisionAppData
    $env:LOCALAPPDATA=$revisionLocalData
}
