param([switch]$Aplicar)
$ErrorActionPreference='Stop'
# Solo dos referencias antiguas verificadas; nunca modifica capas válidas o controladores.
$clave='Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Khronos\Vulkan\ImplicitLayers'
$archivos=@('D:\overwolf\0.282.0.9\ow-vulkan-overlay64.json','D:\overwolf\0.282.0.9\ow-graphics-vulkan64.json')
$registro=Get-Item -LiteralPath $clave
$plan=@(foreach($archivo in $archivos) {
    $valor=$registro.GetValue($archivo,$null)
    if($null -eq $valor){continue}
    if($registro.GetValueKind($archivo) -ne [Microsoft.Win32.RegistryValueKind]::DWord){throw 'El tipo de una referencia cambió; no se aplicó ningún cambio.'}
    [pscustomobject]@{archivo=$archivo;valor=[int]$valor;existe=Test-Path -LiteralPath $archivo;propuesto=1}
})
$plan | ConvertTo-Json
if(!$Aplicar){Write-Output 'Solo consulta. No se modificó Windows.';return}
if($plan.Count -ne 2 -or @($plan|Where-Object {$_.existe -or $_.valor -ne 0}).Count -gt 0){throw 'Las dos referencias ya no coinciden con el diagnóstico; no se modificó Windows.'}
$principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
if(!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){throw 'La reparación de estas referencias de Windows requiere una consola con permiso de administrador.'}
$carpeta=Join-Path 'C:\Users\Emi\Desktop\Emblema\Codex\Revisiones\Kharzun' ('respaldo_vulkan_'+[DateTime]::Now.ToString('yyyyMMdd_HHmmss'))
New-Item -ItemType Directory -Path $carpeta | Out-Null
$plan | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $carpeta 'referencias_originales.json') -Encoding utf8
$lineas=@('Windows Registry Editor Version 5.00','','[HKEY_LOCAL_MACHINE\SOFTWARE\Khronos\Vulkan\ImplicitLayers]')
foreach($item in $plan){$lineas+='"'+$item.archivo.Replace('\','\\')+'"=dword:00000000'}
$lineas | Set-Content -LiteralPath (Join-Path $carpeta 'restaurar_referencias.reg') -Encoding unicode
$cambiadas=@()
try {
    foreach($item in $plan){Set-ItemProperty -LiteralPath $clave -Name $item.archivo -Value 1;$cambiadas+=$item}
} catch {
    foreach($item in $cambiadas){Set-ItemProperty -LiteralPath $clave -Name $item.archivo -Value $item.valor}
    throw
}
Write-Output ('Dos referencias ausentes desactivadas. Respaldo: '+$carpeta)
