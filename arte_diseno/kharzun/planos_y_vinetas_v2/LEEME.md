# Kharzun: paleta terrosa y escala urbana V2

Abrir `index.html`. Se conservó V1 como antecedente. La V2 sustituye la vista general y los tres detalles de arquitectura; las viñetas de La Voz permanecen idénticas.

## Dirección confirmada por el creador

- Capital submarina; predominio de marrones coherentes con arcilla, roca y arena, con muy poco dorado. El azul queda contenido en el agua profunda, sin teñir por igual las fachadas.
- Dimensiones comparables a Riscabruna, siguiendo la identidad Klaimyr ya definida: fortaleza, disciplina militar y presencia regia.
- Forja en una cámara seca dentro del edificio.
- En calles inundadas, caminar apoyado; al esprintar, nadar. Esta regla exterior todavía no se implementó en la versión jugable.
- Primer bloque conservado: forja → dos duelos de instrucción → regreso a forja/arma de la clase y estilo → coliseo sin acompañantes; sin EXP extra y reintento tras derrota.

## Referencia de dimensiones comprobada

La implementación actual de `mundo/riscabruna_ciudad/distrito_urbano.gd:22` define dos recintos:

| Recinto | Dimensiones | Superficie |
|---|---:|---:|
| Carga y Oficios | 130 × 115 m | 14.950 m² |
| Canteros y Anclajes | 130 × 108 m | 14.040 m² |
| Total Riscabruna | Suma de ambos recintos | 28.990 m² |
| Kharzun propuesta | 260 × 112 m | 29.120 m² |

La propuesta es un 0,45 % mayor en superficie de recinto: comparable, sin confundir la dimensión de una malla de terreno con el tamaño urbano. No suma como área jugable el pasaje conceptual entre los distritos de Riscabruna. La forma rectangular de Kharzun y esas medidas son valores de trabajo propuestos para revisar, no una decisión canónica ya aprobada.

El esquema `05_escala_urbana_v2.svg` reserva una capital más amplia alrededor del circuito inicial. Las masas urbanas dan capacidad para viviendas/oficios y continuidad cívica; no fijan el número de edificios definitivos ni inventan encargos, personajes, servicios o condiciones de acceso. No se copian la arquitectura romana, los catorce encargos o el desbloqueo de Riscabruna a Kharzun.

## Cómo leer las láminas

- General: muestra la capital y su tejido urbano, con el núcleo forja/patio/coliseo delante. Calles y plazas evitan resolver el aumento de tamaño agrandando puertas o dejando recorridos vacíos.
- A: se conserva geometría, fachadas, entradas y rampas; materiales ahora cálidos y minerales. Cámara seca confirmada, interior todavía no dibujado.
- B: dos círculos de práctica, instructor al fondo y apertura central amplia, a nivel de la avenida.
- C: acceso sin escalones. El corte del muro es ilustrativo para ver la arena, no un hueco que se deba construir.

Las ilustraciones no son mapas métricos. La comparación de superficie está en el esquema y en `comparacion_escala.json`; los píxeles de las láminas no representan metros. Los edificios de fondo son masas de composición, no diseños finales de palacio/Nazarak/Antico. Las pequeñas figuras de escala de la vista general tampoco son diseños aprobados de NPC.

A/B/C son sectores del núcleo de prueba dentro de una ciudad continua; no introducen nuevas etapas con carga. Las reservas urbanas permiten que la capital tenga su tamaño propio sin cambiar el alcance del primer bloque.

## La Voz

Se conserva la maqueta de cinco viñetas acumulativas y su arte original V1, con las palabras ya aprobadas y elección del nombre al completar la página. La corrección marrón corresponde a Kharzun; no recolorea la cueva aprobada de La Voz. La maqueta no guarda el nombre ni modifica el juego.

## Pendientes antes de construir

Diseños finales de fachadas y personajes; mecanismo de entrada a la cámara seca; altura y transición entre caminar/nadar al esprintar; tratamiento de límites al nadar; detalles narrativos posteriores ya abiertos. No se decide un medidor de oxígeno ni un acceso mágico por inferencia.

## Procedencia y estado

Herramienta integrada de imágenes para cuatro láminas V2, con referencias V1 y paleta de la nueva vista general. Prompts en `PROCEDENCIA_V2.json`; antecedentes de las viñetas y primeras láminas en `PROCEDENCIA_V1.json` y `PROMPT_LAMINA.json`.

Cinco PNG (cuatro V2 y la lámina de viñetas conservada), SVG/XML, JSON, referencias locales y sintaxis de la maqueta comprobados. Sin ejecutar Godot, navegador, editor o depurador; sin pruebas pesadas, créditos Meshy, cambios al juego principal, misiones o guardado.
