# Presentación visual de Salbruma · 23/11/2026

Primera pasada solicitada por el creador para mejorar los gráficos generales conservando el formato 3D pixelado, el protagonista naranja y la identidad costera. Es una mejora del render y los materiales del prototipo, no una sustitución del arte aprobado. Sin descargas, paquetes ni assets externos.

## Cambios visibles

- Más definición por defecto: objetivo aproximado de 360 píxeles internos de alto frente a 270. A 1280 × 720 se pasa de 426 × 240 a 640 × 360. Se mantienen píxeles cuadrados, ampliación sin suavizado y controles F2/F3. La interfaz conserva su escala y tipografía. La arena usa píxel de 2 en lugar de 3 para leer mejor modelos y armas.
- Iluminación compartida por cuatro bandas. En Salbruma, ambiente ligeramente frío y sol cálido, con oclusión ambiental moderada para el contacto entre suelo, personajes y construcciones. Bruma lejana ajustada; sin desenfoque, profundidad de campo ni cambios de cámara.
- Suelo con manchas agrupadas y grano escaso; bordes del sendero y colores más tranquilos. Las normales visuales se calculan desde el mapa de alturas para evitar grandes triángulos de luz sobre el camino. Esto no modifica vértices, alturas ni colisiones.
- Madera con vetas discretas, tejados con juntas y revoque con variación tenue. Material procedural propio, con diferencias leves por objeto y detalle que se atenúa a distancia. Ventanas cálidas. Reutiliza las mismas construcciones y geometría.
- Pasto con menor contraste entre matas, raíces más legibles y puntas controladas. Follaje de moteado más amplio y menos brillante. Las ventanas de visibilidad, viento y apartamiento al pasar se conservan.
- Rocas menos moteadas, con cimas claras y vetas costeras. No cambian sus superficies físicas.
- Agua con crestas y destellos que avanzan de forma coherente, en vez de ruido temporal. Espuma y ondas de pisadas/nado conservadas.
- Corregida la gran mancha blanca detrás del Cayo: fuera del mapa finito, el shader repetía la altura de su borde y clasificaba el mar como espuma. Ahora esas muestras representan agua profunda. No se cambia el plano de agua ni la física del nado.

## Edición

Entorno, sol y paleta de Salbruma: recursos de mundo/salbruma/salbruma.tscn en el Inspector. Esta escena grande solo cambia esos valores de presentación; sus nodos, límites, poblaciones, colisiones y misiones se conservan. project.godot no cambia.

- Definición del mundo: alto_interno de nucleo/pixelado.gd; F2/F3 permiten comparar en juego.
- Definición del duelo: tamano_pixel exportado de ArenaDeCombate.
- Cuatro bandas: shaders/luz_toon.gdshaderinc, compartido con los materiales existentes.
- Materiales de edificios: shaders/material_costero.gdshader. Color, tipo de acabado, intensidad, dirección de veta y tamaño de téxel ajustables. Asignados por elementos_de_salbruma.gd.
- Suelo: intensidad_manchas y colores de shaders/terreno.gdshader, junto a la máscara de senderos existente.
- Agua: intensidad_oleaje, intensidad_destellos, paleta y profundidades de shaders/agua.gdshader. El humedal conserva su tinte propio.

El modelo y los materiales base naranjas del Klaimyr no se rediseñan. Los modelos definitivos de habitantes, enemigos y ambientación siguen pendientes en ART-01/02/05. Tampoco se construyen etapas nuevas ni se modifican las reglas de combate.

## Comparación y rendimiento

herramientas/comparar_graficos_salbruma.gd recorre las mismas posiciones y cámaras de Bajíos, Junco, Marismas, Albor y Cayo, más una arena real. No carga ni guarda la partida personal. Con -- <carpeta> genera PNG y render.json. Capturas locales en ../CapturasGraficosAntes y ../CapturasGraficosDespues.

Muestras orientativas sobre Radeon RX 580, Forward+, ventana 1280 × 720. Mediana de 25 muestras GPU del viewport principal tras calentamiento, en milisegundos:

| Vista | Antes | Después |
| --- | ---: | ---: |
| Bajíos | 2,24 | 2,04 |
| Junco | 1,70 | 1,87 |
| Marismas | 2,25 | 2,29 |
| Albor | 0,95 | 2,04 |
| Cayo | 0,84 | 0,97 |

Son lecturas locales de un viewport, sujetas a cachés, sincronización y frecuencia de GPU; no equivalen al tiempo total de fotograma ni garantizan FPS en otros equipos. La muestra del viewport principal durante combate no incluye toda la arena interna y no se usa como cifra total de rendimiento. El aumento de definición supone más píxeles de trabajo; F2 permite volver a una resolución menor.

Se revisaron las seis capturas con render real: sin errores de shaders ni materiales de error. Se conservan la paleta, el sendero y la posición suroeste/noreste del duelo. El encuadre exacto cerca de carteles/edificios todavía depende de los obstáculos y la cámara existentes; recolocar escenarios o rediseñar esos elementos sigue en el frente de mapas/arte.

## Verificación

Importación sin ERROR/WARNING, ejecución gráfica sin errores y arranque desde el lanzador habitual. Pasaron movimiento/cámara/escalones, siete victorias y entrega del pescador, arena con victoria/retorno/derrota/reintento y las 42 comprobaciones de vida, descanso, inventario, equipo y natación Albor–Cayo. Las advertencias heredadas de cierre de ciertas herramientas headless permanecen en QA-03.

La partida personal no se modifica. No se cambiaron clases, estadísticas, recompensas, progresión, interacción, dimensiones, rutas o transiciones.


## Refinado de modelos posterior · 24/11/2026

El pedido posterior del creador autoriza una pasada de geometría sobre árboles y pueblos disponibles. Se sustituye el árbol sencillo por tres siluetas compartidas y se refinan las catorce casas y dos puestos de Junco/Albor: ramas/raíces, copas irregulares, hastiales, entramados, tejas curvas, contraventanas y lona. Se conserva el render y la paleta de esta primera mejora. No se modifican las escenas grandes, la distribución ni las superficies físicas.

Propuesta visual editable, sin cerrar la arquitectura definitiva que la Guía de Escenarios mantiene pendiente. **REFINADO_ARBOLES_Y_PUEBLOS.md** contiene el alcance, controles de Inspector, huella física y comparación. Antes/después en ../RefinadoEntorno. 296 formas físicas idénticas y 205 árboles con las mismas transformaciones; geometría 19/19, jugabilidad 77/77, fondos de combate, movimiento y encargo correctos. Importación limpia y lanzador comprobado. Sin assets externos ni cambios de partida personal.
