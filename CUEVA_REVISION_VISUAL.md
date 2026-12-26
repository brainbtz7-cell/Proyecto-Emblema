# Cueva de Kharzun · revisión visual autorizada

> Actualización: este bloque ya está en el juego principal. Ver [integración completa y salida desde la posada](INTEGRACION_CUEVA_Y_KHARZUN_PRINCIPAL.md). Las referencias inferiores a trabajo aislado describen el momento de esa revisión.

El creador autorizó abrir la ejecución gráfica en la copia aislada y pidió capturas del recorrido, combate y salvación. Revisión sobre `d940353`, sin actualizar el proyecto habitual `a6a5373`. Se usaron dos perfiles externos de revisión, independientes del habitual y del perfil de juego aislado. No se cambiaron los accesos, los archivos de partida originales ni Windows; no hubo generaciones Meshy, créditos o publicación remota.

## Resultado observado

- Entrada desde la calle mediante E, llegada apoyada al vestíbulo inundado y regreso seguro a Kharzun. Reentrada y avance físico por los cuatro tramos del pasaje hasta la cámara final, sin saltos ni teletransportes intermedios.
- Cámara de juego dentro de paredes/bóveda y protagonista visible durante el recorrido. Perfil pardo submarino y minimapa con contorno y objetivo local activos. La preparación de la revisión sitúa la historia en el encargo de Antico; no se presentan las pruebas del coliseo como jugadas de nuevo.
- Interacción E con El Marcado y su frase documental. Motor e interfaz actuales, protagonista suroeste y rival noreste. Tres acciones principales del jugador y tres del rival; los impactos no fuerzan una victoria anticipada.
- Derrota narrativa sin botones de reintento o cierre manual. Resplandor observado en dos intensidades, fundido y traslado automático a la habitación de la posada.
- Despertar apoyado, cámara interior restablecida, vida de exploración previa conservada (18/18 en la revisión), misma clase/EXP/equipo/objetos. Archivo real confirma `posada`; movimiento disponible después. No se completan denuncia, huida ni origen.

## Problemas visuales corregidos

1. **Paredes del combate omitidas:** el volumen envolvente de la malla agrupada hacía que el filtro de obstáculos la descartara como si tapara a los combatientes. Las paredes y la bóveda llevan ahora la marca existente `conservar_en_combate`, sin cambiar el filtro general de otras regiones.
2. **Luces locales ausentes en el duelo:** la copia general del entorno solo recupera su luz direccional. El contexto de este encuentro conserva ahora las tres luces locales originales de la cueva, con posiciones, intensidades y colores iguales a exploración; se liberan al cerrar el combate.
3. **Pies bajo el HUD:** encuadre específico ajustado a cámara `(0,7.2,12)` y mira `(0,-.15,0)`, ambos editables en `ajustes_cueva`. Las tres rondas se comprobaron con los pies por encima de la banda de acciones. La cámara de exploración no cambia.
4. **EXP superpuesta a la salvación:** se oculta durante una secuencia sin combate visible y reaparece al recuperar la exploración. Sigue disponible durante las peleas. El resto del HUD ya respetaba la secuencia.

Los tres turnos y la salvación se repitieron después de corregir el fondo y el encuadre. No se modificaron la planta, el límite de rondas, las estadísticas, recompensas o el orden narrativo.

## Capturas y evidencia

[Galería final de doce capturas](arte_fuente/cueva_revision_visual/index.html) · [resultado, procedencia y SHA-256](arte_fuente/cueva_revision_visual/resultado.json).

También disponible como carpeta independiente en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CuevaMarcado/galeria/`.

Todas las imágenes muestran la cámara real del juego. Las cuatro primeras proceden del recorrido completo; las ocho restantes del encuentro corregido. Son PNG originales 1280 × 720, copiados sin modificar y con huellas cotejadas. Los veinte originales de ambas pasadas se conservan en `Codex/Revisiones/CuevaMarcado/visual_v1` y `visual_v2`.

| Pasada | Controles | Alcance |
| --- | ---: | --- |
| Gráfica V1 | 53 | Acceso/regreso E, recorrido físico completo, cámara, combate, luz, posada y control. Detectó los problemas visuales descritos. |
| Gráfica V2 | 28 | Encuentro después de corregir paredes/luces/encuadre; pies visibles en las tres rondas, EXP de secuencia, Marca y retorno. |
| Sin ventanas, después de corregir | 29 | Salvación, acceso, cancelación externa, fallos de escritura y recarga real. |
| Sin ventanas, después de corregir | 6 | Presentación ordinaria de impactos/pasivos y retorno. |

**81 controles gráficos y 35 ligeros aprobados**, con marcadores finales y cero fallos. Algunas comprobaciones se repiten entre pasadas; no se presentan como 116 casos únicos de cobertura. Ejecución gráfica real con Vulkan/Forward+ en Radeon RX 580. Registros finales sin errores de scripts, shaders, recursos, Vulkan o avisos de cierre. Solo el comprobador sin ventanas admite la excepción conocida del almacén de certificados raíz de Windows.

Herramienta: `herramientas/revision_visual_cueva_marcado.gd`, con modo `--solo-encuentro` para repetir únicamente la segunda parte. Usa modelo real del protagonista, mundo y física completos, entradas de juego, interfaz, dados y guardado; sin modificar PV del rival ni confirmar por código el resultado de la pelea. Las fases anteriores se preparan solo para ubicar el punto de revisión. Las ventanas se cerraron mediante sus propias ejecuciones al finalizar; no se detuvieron procesos del usuario.

## Pendiente para el acabado en Blender

El escenario sigue siendo la base funcional aprobada para comenzar el trabajo artístico. Falta dar variedad y detalle a roca/techo/suelo, reforzar la lectura submarina y desarrollar la muestra de la cámara principal antes de extenderla al pasaje. La figura de El Marcado es un maniquí provisional, no su modelo 3D definitivo. El resplandor es una representación temporal de la salvación sin inventar el símbolo de la Marca.

La próxima etapa es esa muestra visual en Blender, conservando huella, navegación, cámara y espacios de combate. La denuncia de Antico y la huida mediante viñetas siguen fuera de esta revisión.
