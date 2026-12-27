# Salbruma · recursos costeros recibidos

## Estado

**Incorporado al juego principal por autorización del creador después de revisar las capturas.** Origen aislado `d24d9cf`; respaldo del principal anterior `codex/respaldo-costa-1d5dd16`. Mismo acceso, proyecto y partidas conservados por SHA-256. 82 controles físicos y arranque correctos en el principal, con perfiles temporales.

Este es un **nuevo lote reducido por el creador**. La reducción anterior de casas, árboles y pastos permanece cancelada; no se recuperó ninguno de sus resultados. Ventanas e importación de este nuevo lote autorizadas expresamente por el creador.

## Cambios

- Dos cruces del continente reemplazados por `Puente madera 1`: Bajíos y Marismas. Modelo original de 14.425 triángulos, colocado y escalado; muelles, rampas y embarcaderos conservados. Se mantiene el metadato `tramo_pasarela`.
- Tablero físico por tramos sólidos siguiendo el arco, con solape mínimo para evitar fisuras numéricas al girar el puente. Barandas físicas independientes. Ida y vuelta sin salto y apoyo comprobado durante el cruce completo; discrepancia máxima medida de unos 4,1 cm respecto al perfil de referencia, incluyendo apoyos de orilla.
- Mosaicos de `Piedras conjunto 1` junto a los senderos playeros: hileras bajas adaptadas a la pendiente, solape leve y exclusión de agua e intersecciones. Son detalles decorativos sobre el terreno existente, sin obstáculos físicos que enganchen las patas.
- Tres dunas a `(-3,53)`, `(41,48)` y `(87,63)`, fuera de caminos y cofres. Malla original de 211.044 triángulos, con apoyo enterrado y transición del material al terreno. Altura de colisión precalculada en cuadrículas de 65×65. Se despeja el pasto que atravesaba las dunas. Sombra de silueta desactivada para evitar el contorno artificial de la placa; conserva iluminación por sus normales y recibe sombras del entorno.
- Los dos pastos recibidos, de 88.808 y 89.698 triángulos, repartidos en grupos acotados. Separación de 7 m, lotes de 8 m y alcance de dibujo de 18 m con margen suave. Mallas y texturas compartidas; sin colisión o sombras de cada mata. El relleno liviano anterior conserva la cobertura lejana.
- Arena: no se cubrió el mundo con placas de 94.000–122.000 triángulos. Se proyectó el aspecto de la primera arena en mapas de color/normal sobre el suelo continuo, con muestreo reflejado para evitar cortes de repetición. Se conservan las paletas de Bajíos, Junco y Albor. Los dos modelos originales de arena permanecen intactos en el material de trabajo.

Ninguna malla recibida fue reducida, soldada, remallada o deformada. Se conservaron sus UV. Las transformaciones de colocación/escala y los materiales de contacto son independientes de los originales.

## Validación

- **82 controles** del nuevo contenido: apoyos, cruces reales sin salto, ausencia de nado en los puentes, dunas transitables, geometría original, terreno preparado, siete Krabchio, canal de isla y serialización.
- **107 controles** de regresión de ribera/Albor: accesos de ida/vuelta, viviendas, muelles, cierres, suelo compartido, migración y guardado.
- Arranque sin errores y revisión gráfica con capturas directas. Registros estrictos: errores y avisos del motor hacen fallar la revisión; no basta con terminar el proceso.
- Perfiles temporales en todas las ejecuciones. Sin abrir ni editar la partida habitual. Sin cambios en clases, combate, encargos, recompensas o progresión.

## Rendimiento y límites

Se conservaron los triángulos de los modelos. Las optimizaciones aplicadas son compartir recursos, agrupar instancias, acotar alcance/cantidad visible, generar mipmaps/comprimir texturas para GPU, reducir el coste de sombras pequeñas y usar colisiones físicas independientes precalculadas. La arena utiliza un material sobre el terreno existente en lugar de miles de placas.

La comparación A/B/A se realizó desde la misma cámara con los nuevos detalles visibles/ocultos. Tras acotar el pasto, se observaron unos **7,08 millones** de primitivas totales con detalles y **4,63 millones** sin ellos; GPU aproximadamente **10,6–10,7 ms** frente a **6,9 ms**. El tiempo total por cuadro se mantuvo alrededor de 51–59 ms en esa muestra y fue variable: **no equivale a una garantía de FPS ni a un diagnóstico completo**. El coste del dibujo 3D no explica toda la demora; queda perfilar actualización de mundo, animaciones, física y sincronización antes de reducir más mallas. La prueba inicial más densa dibujaba cerca de 9,1–9,3 millones de primitivas totales; se recortó la distribución sin reducir geometría.

La cota de dibujo mantiene el pasto detallado cerca de la cámara. Puede ampliarse desde `recursos_costeros.gd`, a costa de más triángulos visibles. Las versiones de puentes 2/3 y arena 2 se inspeccionaron como alternativas, pero no se usan en la aventura de este pase. No se incorporaron palmeras o piedras 2 sin necesidad.

## Archivos y reproducción

[Galería de nueve capturas](C:/Users/Emi/Desktop/Emblema/Codex/Entregas/Costa_Salbruma/index.html).

- `arte_fuente/costa_recibida_20261227/origenes.json`: ZIP originales, SHA-256, mapas, cantidades y criterios.
- `mundo/costa/recibidos`: cinco escenas utilizadas, mapas proyectados y perfiles físicos.
- `herramientas/prueba_costa_recibida.gd`: contrato físico del nuevo contenido.
- `herramientas/revision_visual_costa_recibida.gd`: capturas y medición de detalles. Requiere autorización gráfica vigente; acepta `--salida=...` y `--id=uniones` para omitir la medición repetida.
- Herramientas de preparación sin reducción: `preparar_costa_recibida.gd`, `analizar_superficies_costa.gd`, `guardar_superficies_costa.gd` y `proyectar_arena_recibida.gd`.
- Fuentes y registros en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CostaReducida_20261227`. `paquete_preparado.json` fija la revisión por SHA-256.

Sin créditos de Meshy ni publicación remota. Siguiente paso autorizado: diagnosticar la lentitud en la copia aislada, sin reducir más polígonos. No transferir automáticamente posteriores ajustes de rendimiento.
