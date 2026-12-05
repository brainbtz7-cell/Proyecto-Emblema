# Uscita, Escarión y Portavoz · revisión visual del 04/12/2026

El creador pidió acercar estos tres modelos a sus diseños aprobados después de renovar la costa y los pueblos. Se conserva la aventura existente. No se abren el editor, el juego gráfico ni el depurador para la verificación final: imágenes con Blender en segundo plano y pruebas Godot sin ventana.

## Referencias exactas

| Modelo | Lámina del creador conservada en el proyecto |
| --- | --- |
| Uscita | `arte_fuente/fauna_costera/referencias/uscita.png`: Gacela costera estilizada en cuatro vistas. |
| Escarión | `arte_fuente/fauna_costera/referencias/escarion.png`: Escarión en estilo toon 3D. |
| Portavoz | `arte_fuente/referencias_aprobadas/catalogo_klaimyr/portavoz_klaimyr.png`: Portavoz reptiliano en pose T frontal. |

No se usan las primeras versiones históricas del protagonista como referencia de diseño. Se conservan las piernas, cola, rostro estrecho y hocico acortado aprobados posteriormente por el creador.

## Cambios

- **Uscita:** unión de las masas de cuerpo/cuello y cráneo/hocico, franjas marfil en cara/flancos/grupa y vientre, cañas grises, ojos apoyados en la superficie facial, cuernos curvos con estrías, membranas de orejas/cola cerradas con espesor y nervaduras, continuidad del tobillo y pezuñas hendidas con bordes suavizados.
- **Escarión:** superficie continua de cuerpo/cabeza y segmentos de patas; ojos integrados, placas con bordes diferenciados que envuelven los costados y siguen el volumen redondeado del cuerpo, collar más contenido y placas alrededor de la cola. Paleta terrosa con variación controlada.
- **Portavoz:** distribución naranja/marfil angular en el rostro, placas pequeñas de ceja y línea del labio; colores de escamas más próximos entre sí, base oscura bajo hombros/rodillas, relieve abdominal suave y normales de escamas revisadas. Casquetes sin reversos hundidos que provocaban facetas oscuras; hebilla del pecho adelantada para verse completa y tira de lino junto a la tela existente. Se conserva la melena larga y la silueta aprobada.

Las piezas de fauna se agrupan por articulación: Uscita pasa de 63 a **15 mallas**, Escarión de 89 a **16**. La geometría orgánica aumenta a aproximadamente 52 mil y 61 mil vértices de fuente, respectivamente. No equivale a una retopología final ni a una medición de rendimiento en GPU.

## Integración y edición

Se sustituyen los GLB que ya instancian las escenas de exploración y combate; no hace falta una nueva partida. Fuentes `.blend` actualizadas y referencias empaquetadas. No cambian los controladores, cámara, colisiones, cifras, premios, misiones, puntos de aparición ni reglas de caza/reposición. Krabchio, Desgarracarnes y los restantes Klaimyr mantienen sus archivos de modelo.

Fauna: `herramientas/blender/construir_fauna_costera.py -- --solo uscita,escarion`, con el acabado localizado en `refinar_fauna_costera.py`. El selector permite reconstruir únicamente esos dos modelos. El taller compartido no se modifica.

Portavoz: `herramientas/blender/refinar_portavoz_actual.py` abre y refina el nativo existente sin recalcular sus pesos. `arte_fuente/estudios_klaimyr/acabado_portavoz.json` permite ajustar colores, rugosidades, relieve y suavizado. Las posiciones y colores previos de las superficies se conservan en atributos Blender para evitar acumulación al repetir el acabado. El generador de base invoca este mismo paso solo para el Portavoz articulado, sin cambiar otros perfiles. Se actualizan tanto el GLB jugable como el estático del catálogo.

Cada ejecución compara los pesos y matrices del esqueleto antes/después. Comparación adicional con los GLB respaldados: **16 / 17 / 24 huesos**, nombres y matrices de reposo idénticos, error máximo **0**, posiciones finitas y pesos normalizados.

## Revisión

[Abrir galería de los tres modelos y sus referencias](arte_fuente/refinado_personajes/revision/index.html). Son renders de las fuentes con iluminación de estudio; no capturas del juego ni garantía de apariencia idéntica bajo cada luz del mapa. Se pueden ampliar las imágenes. El encuadre de la aventura no se modifica.

Para probarlos en la aventura: abrir `Jugar_Proyecto_Emblema.cmd` en la carpeta Emblema y elegir **Continuar**. El protagonista ya usa la revisión; las manadas existentes usan los dos animales actualizados.

## Verificación

- Importación final sin ERROR ni WARNING de Godot.
- Portavoz: **50 comprobaciones**, armas/agarres, ataques, marcha, nado, copias independientes y cápsula conservada.
- Fauna: **73 comprobaciones**, perfiles, neutralidad, poblaciones, apoyo, interacción, guardia, victorias, retirada y retorno.
- Galería funcional: **38 comprobaciones**, esqueletos, escala, duplicados, restauración de poses y materiales Anómalos independientes.
- Regresiones de movimiento/cámara/agua y encargo Uscita completadas sin ventana.

Se actualizan dos expectativas históricas de la herramienta de fauna: el Cayo ya tiene siete Krabchio por pedido del creador y Asaltantes ahora es el reconocimiento exclusivo de misión. No se modifica el mundo para satisfacer la prueba. La comprobación de marcha toma un ciclo completo con paso fijo, porque comparar únicamente el último fotograma podía coincidir con la postura inicial y producir un falso fallo.

Persiste QA-03 heredado: cuatro ObjectDB de audio al cerrar la herramienta histórica del encargo. El ensayo del Portavoz silencia los sonidos para no dejar efectos pendientes al avanzar su ciclo de prueba. No hay errores nuevos de compilación. Registros y respaldos de esta revisión en `../PortavozRevision20261204/`; las partidas personales no se leen ni sobrescriben.

## Pendiente de revisión

El creador debe revisar el parecido y los materiales jugando. Estas son adaptaciones originales de sus láminas, no un reemplazo de las referencias aprobadas. Retopología/UV finales, mapas de detalle y pulido de deformaciones siguen pendientes. No se agregaron assets externos ni se publicó en GitHub.

## Corrección del rostro redondo · 05/12/2026

Devolución del creador: los tres modelos mejoraron, pero el Portavoz seguía demasiado redondo. La revisión 3 modifica la geometría facial: frente y hocico con planos y biseles, laterales de mandíbula en diagonal y mentón más estrecho y definido. No se estira el hocico. Se reapoyan las escamas sobre la nueva superficie para mantener su relieve y se conservan las narinas visibles. Ojos, melena, cuerpo, rig y lógica de juego se conservan.

El ajuste está en `herramientas/blender/rostro_angular_portavoz.py`, llamado por el mismo acabado existente. Intensidad, contorno por altura, planos anteriores, bisel y punta del mentón son editables en `acabado_portavoz.json`, bloque `rostro_angular`. Sus coordenadas corresponden a la anatomía de fuente, antes de la escala de importación. Repetir el generador parte del respaldo de posiciones de Blender, sin acumular estrechamientos. Se exportan el nativo y ambos GLB habituales.

La galería conserva una comparación antes/después con igual encuadre e iluminación de estudio. Las otras dos especies y sus imágenes no se modifican. Verificación sin ventanas: 50 comprobaciones del Portavoz, importación sin ERROR/WARNING y regresiones de movimiento/agua y encargo completadas; QA-03 heredado sólo al cerrar el encargo. Comparación de geometría: ojos idénticos y error 0 fuera de la región facial; matrices de los 24 huesos y pesos conservados. Registros y respaldo de esta corrección en `../RostroAngularPortavoz20261204/` (la carpeta conserva la fecha de inicio de la revisión).

## Expresión seria y mirada definida · 05/12/2026

La devolución siguiente señala que el diseño aprobado tiene una mirada más seria y rasgos más definidos. Revisión 4: se reconstruyen las seis piezas oculares con una abertura almendrada más pequeña, iris ámbar sin el borde claro anterior y pupila vertical. Se adapta la geometría de las órbitas a esa abertura; arco superior afilado y párpado inferior fino, sustituyendo la lectura de ojos salientes bajo cejas redondeadas. El mentón se compacta y la boca adopta un trazado más corto y sobrio. Las comisuras se limitan al frente del hocico, evitando que la proyección alcance la cara lateral o el cuello y produzca una sonrisa aparente.

`herramientas/blender/mirada_portavoz.py` reúne la adaptación de las órbitas y la reconstrucción ocular. El bloque `expresion_seria` de `acabado_portavoz.json` permite modificar tamaño, inclinación, posición y colores oculares, reducción de las cejas/mentón y proporciones de la boca. No se modifican las referencias aprobadas. Fuente Blender y ambos GLB habituales actualizados; los otros modelos y sus imágenes se conservan.

Los nombres Ojo_/Iris_/Pupila_ se conservan para el parpadeo de FiguraPortavoz. Las seis mallas oculares nuevas reciben peso 1 del hueso Cabeza; el contrato de pesos del cuerpo/indumentaria y los 24 huesos se valida por separado. Matrices de reposo idénticas, vértices finitos y pesos normalizados en la exportación. La prueba del Portavoz añade reconocimiento de seis piezas, cierre y reapertura del parpadeo: **53 comprobaciones** sin fallos. Importación sin ERROR/WARNING, movimiento/agua y encargo completos sin ventana; QA-03 heredado al cerrar la herramienta del encargo. Registros y respaldo en `../PortavozMirada20261205/`.

La galería actualiza el antes/después a esta devolución, bajo igual luz y cámara de estudio. Son renders de la fuente, no una aprobación del parecido por parte del creador ni capturas de juego. Se mantiene pendiente su revisión visual. No se abre el editor ni el depurador.

## Devolución y continuidad · 05/12/2026

El creador indica que mejoró y se acerca bastante, pero todavía no es el rostro buscado. Se conserva la adaptación actual como provisional y se deja de refinarla por ahora, sin declararla arte final aprobado. Pide recomendar el próximo frente; se propone el vestuario 3D intercambiable del primer conjunto existente (EQ-07). La implementación de esa propuesta queda pendiente de su elección.
