# Bandido robusto · estudio 3D de la referencia 12

**Estado vigente:** el creador aprobó visualmente esta pasada y autorizó continuar con los otros diseños. El catálogo actual está en CATALOGO_KLAIMYR_3D.md. El 29/11/2026 se incorporó una **copia jugable con rig**, descrita en BANDIDO_ROBUSTO_JUGABLE.md; este estudio y su GLB aprobado permanecen intactos. Los apartados siguientes conservan el historial de modelado estático.

El creador eligió expresamente **12 · Bandido robusto de manos vacías**, del ZIP `Emblema_Imagenes_Desde_2026-10-05_Completo.zip`. La imagen concreta es `05_Bandidos_Klaimyr/Bandido reptiliano de manos vacías.png`; copia intacta en `arte_fuente/referencias_aprobadas/bandido_robusto_manos_vacias_referencia.png`. Procedencia y SHA-256 en `arte_fuente/estudios_klaimyr/referencia_bandido_robusto.json`.

La referencia tiene **piernas y cola**. La aclaración anterior del creador describía esa anatomía bípeda; interpretarla como un pedido de quitar las piernas fue un error, corregido para este frente. No se usa la lámina Bastiones ni el capitán pétreo del colega. Las dos tandas anteriores están descartadas y no cuentan como diseños aprobados. El índice del ZIP aclara que incluye variantes/correcciones; la elección de esta pieza no aprueba automáticamente las otras 78 imágenes.

## Abrir y revisar

- **Ver_Modelos_Klaimyr.cmd** abre el catálogo en Godot; elegir el robusto 12 para consultar este estudio. La escena individual sigue siendo herramientas/estudio_bandido_robusto.tscn.
- **Abrir_Bandido_en_Blender.cmd** abre el archivo nativo en Blender 5.2 instalado. También se puede abrir directamente `arte_fuente/estudios_klaimyr/bandido_robusto_estudio.blend`.
- En Godot: **V** alterna tres cuartos, frente, perfil, espalda y rostro; **C** oculta la indumentaria; **M** muestra arcilla; **S** muestra silueta; **P** compara con la definición del juego; **Espacio** gira; **R** vuelve a la vista inicial; **Esc** sale.
- En Blender: la colección **01_Anatomia** contiene la piel y sus detalles; **02_Indumentaria**, el equipo ocultable; **03_Referencia_elegida**, la imagen original empaquetada. El modelo se guarda con la cámara del estudio encuadrada.

## Qué se entrega

Una sola pieza con cuerpo ancho, abdomen prominente, cuello grueso, hocico corto, órbitas y narinas excavadas, ojos de iris ámbar, manos con garras, dos piernas y pies separados, cola posterior con aleta y membranas de antebrazo. La piel corporal se fusiona con remallado volumétrico y suavizado en Blender; no es una composición de las placas de las pruebas anteriores. Los ojos, garras, crestas y membranas conservan piezas editables.

La ropa y el bloqueo de color orientan la comparación con la imagen y se pueden ocultar para juzgar la anatomía. El acabado de escamas, rostro, proporciones y materiales sigue pendiente de revisión del creador. La imagen elegida es una vista única: la profundidad y las superficies de espalda que no muestra son interpretaciones provisionales para completar el volumen. Es un estudio de volumen; la elección de la referencia no equivale a aprobación visual de esta adaptación.

## Pasada de rostro · 24/11/2026

El creador indicó que la base se acerca más a su idea y eligió priorizar **rostro más cercano a la referencia**. Se conserva la misma pieza y dirección corporal; no se derivan variantes ni se inicia animación.

- Hocico con planos redondeados y mandíbula más definida, reduciendo el aspecto de esfera.
- Boca cerrada con surco y apoyo esculpidos en la piel, sin el labio tubular superpuesto ni la sonrisa anterior.
- Pómulos y párpados integrados, ojos de iris ámbar y narinas laterales excavadas, sin esferas decorativas dentro de los orificios.
- Escamas de bajo relieve en frente y mejillas, con mayor densidad de malla localizada; crestas más barridas hacia atrás y material óseo mate.

Renders actuales en `../EstudioBandidoRobusto_RefinadoRostro/`: `00_rostro_anterior.png` conserva la base anterior; `03_rostro_arcilla.png` y `04_rostro_color.png` muestran el refinado. Capturas Godot en `../CapturasBandidoRostroRefinado/`. Las imágenes de la primera base quedan en sus carpetas originales.

Sigue siendo una interpretación en revisión, con escultura densa y sin rig. El usuario eligió el frente de trabajo; no se toma esa elección como aprobación final del rostro o del resto del modelo.

## Fuentes y exportación

- Archivo nativo: `arte_fuente/estudios_klaimyr/bandido_robusto_estudio.blend`, con referencia empaquetada.
- Resumen de geometría: `arte_fuente/estudios_klaimyr/bandido_robusto_estudio.json`.
- Exportación: `personajes/modelos/klaimyr/bandido_robusto_estudio.glb`.
- Construcción reproducible: `herramientas/blender/construir_bandido_robusto.py`. Volver a ejecutarla **sobrescribe** el estudio y la exportación; guardar aparte cualquier edición manual que se quiera conservar. El archivo .blend se puede editar sin usar el generador.
- Renderizar el archivo nativo actual, sin reconstruirlo: `herramientas/blender/renderizar_bandido_robusto.py`; `-- --solo-rostro` limita los renders a los acercamientos en color y arcilla.
- Importación: `herramientas/importar_estudio_bandido.gd` activa COLOR_0 como albedo, conservando los colores lineales de la piel en Godot. Solo afecta esta exportación mediante su archivo .import.

Las dimensiones se eligieron para modelar y revisar, no establecen una altura canónica ni alteran la cápsula física de un personaje. El estudio todavía tiene densidad de escultura, sin retopología/UV finales, rig o animaciones. Antes de usarlo como personaje de campaña faltan revisión visual, optimización y preparación de animación. No se presentaron gestos estáticos como ataques terminados.

## Verificación y alcance

`herramientas/revisar_bandido_robusto.gd` verifica la importación, geometría finita, apoyos de ambos pies, colores de piel y uso por el material, indumentaria separable, restauración de materiales, giro y definición de juego. **15 comprobaciones sin fallos**; importación sin ERROR/WARNING, recorrido técnico y encargo de siete Uscita correctos, y lanzador verificado. Estos controles técnicos no sustituyen la revisión artística. Capturas actuales en `../CapturasBandidoRostroRefinado`; renders del archivo nativo en `../EstudioBandidoRobusto_RefinadoRostro`. Las capturas de la primera base permanecen en las carpetas anteriores.

El visor no carga ni sobrescribe la partida. Ningún NPC, protagonista, estadística, misión, cámara de exploración, colisión, escena de mundo o project.godot fue reemplazado. No se instalaron herramientas, paquetes o assets externos ni se usaron servicios de generación 3D. Blender ya estaba instalado. Todo permanece local, sin push.

La pasada de rostro se volvió a verificar: 15 comprobaciones del visor correctas, importación Godot sin ERROR/WARNING, movimiento y encargo correctos. Comparación de arcilla con la misma cámara en `05_comparacion_rostro.png`; estos controles no constituyen aprobación artística.
