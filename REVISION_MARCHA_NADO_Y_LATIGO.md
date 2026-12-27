# Revisión visual de marcha, nado y candidatos de látigo

Realizada con autorización expresa del creador en la copia aislada, con perfiles temporales. **98 controles gráficos correctos**: 53 del recorrido real de Kharzun, 30 de seis clips recibidos y 15 del ensayo con látigo. Las tres ejecuciones finales cerraron normalmente y sin errores o avisos del motor. Principal `da12678` y sus scripts/datos funcionales relevantes conservados, sin traslado o cambios de reglas.

[Galería y secuencias de cuadros originales](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Revision_Marcha_Nado_y_Latigo/index.html).

## Marcha y nado

Se usó el jugador real, su cámara, suelo físico y ambiente pardo de Kharzun; Domador N1, armas ocultas en exploración. Tres vistas de marcha y cuatro de nado con entradas físicas. Velocidad observada aproximadamente3m/s y7,8m/s; seis articulaciones de referencia —cabeza, pelvis, ambos pies y manos— permanecen dentro de márgenes de pantalla durante los tramos, incluido el costado y la espalda. Regreso al suelo comprobado en los siete tramos. Las capturas de la marcha muestran alternancia de apoyo y movimiento de las piernas; no apareció el deslizamiento evidente de la configuración anterior. La calibración numérica previa sigue vigente, no se añadió bloqueo artificial de pies.

El ancla de cintura ya incorporada funciona sin sacar al protagonista del encuadre: **no hicieron falta cambios adicionales de cámara o velocidad**. Se conservaron el recorrido y el agua. Se capturaron140 cuadros de los siete tramos, más22PNG de detalle. Son recorridos separados preparados para inspección; no una partida completa. El coste de capturar cuadros impide usar los FPS de esta prueba como medición normal de rendimiento.

## Clips disponibles y recomendación

Inventario real de14 clips, incluido reposo/salto. No hay un clip específico de látigo. Compatibles con el esqueleto actual, sin retargeting a otro personaje:

| Clip recibido | Evaluación para Domador |
|---|---|
| `Charged_Slash` | **Mejor base del ataque lateral.** Movimiento de cuerpo y brazo aprovechable. Se ensayó con el mango siguiendo la palma derecha y la izquierda libre. |
| `Axe_Breathe_and_Look_Around` | **Base de guardia:** usar el tramo estable de respiración y preparación; recortar las miradas alrededor. |
| `Charged_Upward_Slash` | Alternativa ascendente, requiere más ajuste; no se añade una habilidad o golpe extra. |
| `Attack` | Preparación y remate de hacha, con flexión demasiado profunda y manos próximas: menos adecuado para el látigo. |
| `Axe_Stance` | Demasiado encorvado como guardia habitual del Domador. |
| `Cautious_Crouch_Walk_Forward` | Marcha agachada, no reposo de pelea. |

**Ensayo visual, no integración:** el visor monta el mango sobre la mano derecha del clip y conserva el movimiento nativo de la muñeca; no fuerza a la izquierda a sujetar un asta. Utiliza la malla del látigo y su correa existentes. Muestra material útil, pero **la correa aún cruza el torso y el giro del cuerpo es excesivo** en parte del barrido. El siguiente ajuste concreto es recortar/limitar ese giro, conservar la mirada hacia el rival, dirigir la correa fuera del volumen del personaje y fijar una única fase de contacto. Hasta entonces el combate mantiene `GestosDomador` actual. El ensayo no se presenta como agarre/latigazo final, no cambia daño, Rastreo, duración de efectos ni respuesta del compañero.

## Evidencia y límites

Registros finales e inventario: `arte_fuente/revision_marcha_nado_latigo/`; capturas originales SHA-256 en `capturas_manifest.json`. Código reproducible: `herramientas/revision_visual_marcha_nado_latigo.gd`, argumentos `--salida=<carpeta> --modo=ciudad|clips|latigo`, y `herramientas/inspeccionar_clips_portavoz.gd`. Requiere permiso gráfico y perfil temporal.

Los intentos `clips_originales_v1/v2` son antecedentes: se corrigieron una llamada inexistente del visor y una comprobación que consultaba `current_animation` después de terminar el clip, en vez de `assigned_animation`. No eran fallos del juego ni se modificó el runtime para ocultarlos. Resultado final de comparación: `clips_originales_v3_final`,30 controles correctos. Ensayo válido: `latigo_ensayo_v1`,15 correctos. No se generaron imágenes, sonidos o modelos nuevos; sin créditos Meshy, cambios de partidas o publicación remota.
