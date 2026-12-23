# Salto del Portavoz y rocas costeras recibidas

Revisión del 19/12/2026, preparada y comprobada en la copia aislada antes de trasladarla a la carpeta jugable. Fuentes originales de `Pendientes` conservadas, sin compras, créditos ni publicación remota. Kharzun queda para el siguiente paso.

## Salto y causa de los brazos inmóviles

Se incorpora exclusivamente `Regular_Jump` del ZIP recibido como biblioteca adicional; no se sustituye el modelo aprobado ni sus materiales, armadura o ajustes de manos. Los 28 huesos originales coinciden con el rig anterior; la biblioteca completa los canales constantes de los 35 huesos actuales, incluida la cola añadida, para evitar arrastrar poses de otras acciones.

La primera revisión detectó una mezcla que retenía el reposo: el salto se muestrea según la física, pero una mezcla temporal de 0,08 s con el reloj de animación detenido no terminaba nunca. Se elimina esa mezcla en el muestreo del salto. La prueba ahora mide rotaciones reales de brazo y rodilla, además del nombre de la acción, y la segunda revisión gráfica confirma su movimiento.

La elevación del FBX se retira para no sumarla a la parábola del controlador. La flexión de aterrizaje se conserva. El clip retiene su duración original al convertir a 60 FPS; la biblioteca importada dura 1,883 s por el último intervalo de muestreo. El salto, salto doble, altura, control horizontal y nado conservan su lógica. No se añade sonido de salto. Las armas siguen ocultas durante la exploración.

Ajustes en el Inspector: `jugador/perfil_animaciones_meshy.gd`, biblioteca, fases despegue/ápice/apoyo, recuperación y respuesta de pose. La recuperación visual no inmoviliza al personaje. El adaptador está en `jugador/salto_visual_meshy.gd`.

## Rocas

| Recurso | Triángulos originales | Preparados | Colisión |
|---|---:|---:|---|
| Roca costera 1 | 2.220.000 | 15.000 | Convexa de 25 puntos |
| Roca costera 2 | 2.288.450 | 15.000 | Convexa de 26 puntos |

Reducción conjunta del 99,33 % en triángulos; texturas PBR de hasta 2K y normales sin compresión JPEG. Pivote apoyado y pequeña penetración ajustable para evitar que floten. El casco físico se prepara una sola vez, sin escanear la malla al cargar el mundo.

Escenas recolocables: `mundo/costa/modelos/roca_costera_1.tscn` y `roca_costera_2.tscn`. Variante, tamaño, hundimiento y colisión editables. El catálogo comparte modelos/materiales. Antes de cargar registra únicamente los seis identificadores de sus texturas si aún no están en la caché del motor; así se pueden trasladar importaciones puntuales sin avisos de UID ni una importación global. La comprobación final en la carpeta jugable no presenta avisos de recursos. Se reemplazan 13 ubicaciones existentes: siete en Bajíos, dos junto al Cayo y cuatro en el borde de Albor. No aumenta la densidad de obstáculos; los cierres técnicos de Albor se conservan y sus rocas nuevas son decorativas.

## Comprobaciones y evidencia

- 25 comprobaciones acotadas de salto/rocas: rig, canales completos, rotación real de brazos/rodillas, salto doble, altura, aterrizaje, retorno al reposo, nado, armas ocultas, materiales y rayos contra colisiones. Cambio máximo observado de brazo 1,237 rad y rodilla 2,305 rad; altura física 1,571 m y apoyo de dedos a -3,0 cm en el plano de prueba.
- 24 comprobaciones de regresión de locomoción y 26 de sicario/cierres: aprobadas.
- Revisión gráfica autorizada del mundo real: 43 controles, incluidos los archivos de captura, sin fallos. Sicario visible y apoyado después de examinar el cuerpo; cerco norte exterior cerrado; salidas de Albor al Sendero y Praderas y retorno válidos con fundido. No se jugó el combate completo contra el sicario en esta pasada.
- [Galería y secuencia de 21 fotogramas](arte_fuente/salto_rocas_costas_20261219/galeria.html). Trece capturas principales. La secuencia se capturó a velocidad reducida para inspección y no mide FPS del juego.
- Registros y medidas junto a la galería; procedencia y huellas en `arte_fuente/recepcion_costera_20261219` y `huellas_salidas.json`.

Tras incorporar el conjunto, la carpeta jugable pasó de nuevo el arranque y las 25 comprobaciones específicas de salto/rocas, usando las importaciones puntuales ya preparadas. Base estable anterior: `1bf0efafed920d1b35e6bfdc43cc81da9fd9dc5b`.

Los verificadores usan perfiles temporales; no se abrió ni escribió la partida habitual. Se comprueban salida y marcadores finales, no solo el código de proceso. No se regeneró el terreno ni se cambiaron misiones, recompensas, clases o guardados. Las pruebas no garantizan todos los casos posibles de terreno o combate.

## Para probar

Cerrar y volver a abrir con `Jugar_Proyecto_Emblema.cmd`; usar Continuar. Saltar quieto y avanzando: brazos y rodillas deben acompañar la subida, abrir la postura en vuelo y recuperar apoyo. Revisar las dos rocas en el camino de Bajíos y bordes del Cayo/Albor. No hace falta Nueva partida.
