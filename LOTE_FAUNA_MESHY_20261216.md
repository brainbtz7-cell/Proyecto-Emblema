# Ocho modelos de fauna recibidos · 16/12/2026

**Actualización · 17/12/2026:** nuevos Bardo/Profeta recibidos y Krabchio propios incorporados; [guía y verificación vigentes](BARDO_PROFETA_KRABCHIO_MESHY_20261217.md). Las descripciones de modelos y rigs inferiores corresponden a la entrega histórica.

**Revisión posterior de Serrabeak:** refinados reposo y ataque desde el video del creador y corregida la mezcla de acciones del adaptador compartido. [Estado vigente, parámetros y nueva galería](SERRABEAK_REFERENCIA_20261216.md). Las capturas e informes del lote inferior documentan su integración inicial.

Las copias para el juego están en `fauna/modelos/lote_meshy_20261216`. Sustituyen las figuras de las escenas habituales de exploración, cacerías y combate, incluido Serrabeak. Basta cerrar y volver a ejecutar el juego: no hace falta Nueva partida.

| Fuente del creador en Desktop/Emblema | Vértices | Huesos finales | Altura de referencia |
| --- | ---: | ---: | ---: |
| Uscita_Especial.glb | 53.524 | 37 | 1,80 m |
| Uscita_Anomalo.glb | 51.926 | 27 | 1,80 m |
| Escarion.glb | 73.863 | 62 | 0,95 m |
| Escarion_Especial.glb | 73.633 | 26 | 0,95 m |
| Escarion_Anomalo.glb | 57.068 | 28 | 0,95 m |
| Krabchio.glb | 71.930 | 46 | 1,00 m |
| Desgarracarnes.glb | 62.921 | 66 | 1,65 m |
| Serrabeak.glb | 85.839 | 40 | 4,00 m |

Los originales se conservaron intactos fuera del repositorio. Estas fuentes traían esqueleto y materiales, pero ningún clip. El Uscita común anterior mantiene sus siete animaciones recibidas, incluido el nado.

## Animación y reparación

Cada copia nueva contiene cinco clips esqueléticos independientes: `Reposo`, `Caminar`, `Correr`, `Ataque` y `Derrota`. Se preparan a 30 fotogramas por segundo; no modifican el movimiento del controlador ni las tiradas o el daño. El golpe adapta su preparación, contacto y recuperación a los tiempos que ya usa el combate. La derrota se mantiene al terminar hasta que el encuentro retira la figura.

En Serrabeak se añadieron seis huesos para las dos patas delanteras, antes arrastradas por el tronco, y se redistribuyeron suavemente sus pesos. Las alas descansan hacia atrás. En Krabchio se añadieron otros seis huesos: dos patas caminadoras estaban ligadas a las pinzas; ahora tiene seis patas independientes de estas. La geometría y las coordenadas de textura de reposo no se remodelaron.

Los materiales PBR recibidos se conservan. Solo las copias para el juego reducen las imágenes a un máximo de 2K, siguiendo el presupuesto ya usado por la fauna anterior. No se generaron modelos nuevos en Meshy ni se gastaron créditos.

## Qué puede ajustarse

- Las escenas pequeñas de cada modelo permiten cambiar escala, nombres de las plantas y articulaciones.
- `figura_fauna_lote.gd` expone velocidades de marcha/carrera, umbral de carrera, región de las plantas y compensación del relieve. Reutiliza el apoyo compartido y la actualización por distancia existentes.
- `herramientas/blender/animar_lote_fauna_meshy.py` reconstruye los clips y las reparaciones desde los ocho originales. Requiere Blender y el argumento `--trabajo=<carpeta de informes>`; `--modelos=<identificadores separados por coma>` permite preparar solo una especie.
- Cualquier clip puede reemplazarse por animación artística más elaborada conservando sus nombres y el adaptador. Estos cinco movimientos son una primera animación funcional, no captura de movimiento ni acabado definitivo.

## Aparición y límites

Los especiales siguen desbloqueándose con las entregas acordadas del Domador, sin repetir el premio. Los Anómalos de Uscita y Escarión usan sus propios materiales, sin añadirles la recoloración/cristales genéricos. Conservan las reglas y recompensas Anómalas existentes. Las probabilidades, atributos, niveles, colisiones, misiones y reaparición individual de 180 segundos no cambian.

Los diseños propios especiales/Anómalos de Krabchio y Desgarracarnes siguen pendientes: los rasgos provisionales existentes se conservan sobre sus nuevos modelos normales. Tampoco se añaden vuelo, nado o habilidades nuevas por el aspecto de un modelo.

## Verificación

Los informes, capturas y resultado final se guardan en `arte_fuente/lote_fauna_meshy_20261216`. La revisión gráfica y las pruebas pesadas fueron autorizadas expresamente por el creador para esta tarea. Se usan perfiles temporales y no se toca su partida habitual. Las capturas corresponden al banco de animación en Godot; no son capturas de todo el recorrido de la aventura.

- 170 controles del lote: clips, materiales, apoyo, ataque/recuperación, caída, restauración y Anómalos en arena.
- 37 controles de regresión de los actores Uscita/Escarión.
- 35 controles de hitos y compatibilidad del Domador.
- 55 comprobaciones con las cuatro cacerías reales, sus duelos, premios únicos, diario y guardado/carga.
- 38 controles de menú, población, puntos de aparición y continuidad de Salud, equipo, EXP, entregas y temporizadores.

Se revisaron capturas de las cinco fases por modelo (40 PNG). La primera revisión detectó caídas elevadas y alas demasiado abiertas; se corrigieron antes de esta entrega. Serrabeak recoge las patas y se desploma sobre el pecho, evitando apoyar toda la figura sobre una pluma. Los movimientos siguen siendo provisionales y pueden refinarse artísticamente.

La copia en arena de accesorios rígidos descubrió un fallo del muestreo de plantas: ahora ignora esas mallas sin piel y mide solo el animal. Se repitieron las cacerías sin errores de script. Persiste el aviso del almacén de certificados de Windows. La prueba de dos cargas del mundo mantiene el aviso previo de 75 objetos al cerrar; su origen sigue pendiente y no se presenta como resuelto por esta integración.

[Galería de las 40 capturas](arte_fuente/lote_fauna_meshy_20261216/galeria.html). El archivo Blender de Serrabeak, con rig corregido y clips, queda junto a los informes; la carpeta está excluida de la importación del motor.

La medición gráfica corta en la aventura real, con 35 criaturas y Radeon RX 580 a 1280 × 720, dio medianas de 30,11 ms por cuadro en reposo y 29,86 ms caminando (aproximadamente 33 FPS). GPU: 13,2–13,3 ms de mediana. Carga de recursos: 10,61 s; construcción del mundo: 11,59 s. Son dos muestras de tres segundos tras estabilizar la llegada, sin otra prueba pesada simultánea: no equivalen a 60 FPS generales ni a una medición de todo Salbruma. [Datos del motor](arte_fuente/lote_fauna_meshy_20261216/informes/rendimiento.json).
