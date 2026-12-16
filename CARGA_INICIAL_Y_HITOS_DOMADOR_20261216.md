# Carga inicial, población y cacerías · 16/12/2026

Pedido del creador: arrancar más rápido conservando la calidad, misiones y guardado; retirar cuatro Uscita y dos Escariones, dispersarlos y habilitar las cacerías del Domador por entregas de historia. Confirmó que no requieren avistar la especie ni completar otra cacería, conservando niveles de uso y premios anteriores.

## Resultado y límites de la medición

Pruebas acotadas **sin ventanas**, Godot 4.7.2, perfil temporal independiente. No se abrió el debugger ni se hicieron capturas, importaciones globales o simulaciones numerosas de combates.

| Medición sin ventanas | Generación anterior | Versión preparada |
|---|---:|---:|
| Construcción y preparación del mundo, incluidos 16 pasos de física | 25,50 s | 10,82 s |
| Lectura de recursos | 9,94 s | 7,50 s |
| Fauna común presente | 35 | 35 |

La construcción bajó **57,59 %** en esta comparación. Ambas muestras ya usan las cantidades reducidas: la mejora medida aquí corresponde principalmente a preparar geometría. La lectura de archivos depende también de la caché del sistema y de otros procesos; estos tiempos no son una garantía de arranque gráfico ni una medición de FPS. Sigue existiendo una pausa al incorporar todos los nodos del mundo; no se declara una carga instantánea ni se ocultan regiones para acelerar el resultado.

Desde «Comenzar aventura», los recursos del mundo se preparan en segundo plano, con un trabajador. La portada sola no inicia esa carga. Al elegir Nueva partida o Continuar se muestra el avance y se bloquean las opciones repetidas hasta entrar; los nodos se incorporan desde el hilo principal. Se conserva la confirmación previa a reemplazar una partida.

## Geometría y calidad

`mundo/preparados/` contiene cuatro recursos comprimidos sin pérdida:

- Relieves de Salbruma, Junco y Albor, con las mismas mallas, alturas, normales y colisiones.
- Máscaras de sendero y costa de Salbruma.
- 37 formas de colisión de patios y galerías de Riscabruna y los puntos exactos de sus dos calzadas. No se guardan buffers gráficos de MultiMesh: sus colores, orden y malla se reconstruyen como antes desde los puntos.

Se contrastaron las huellas de alturas/vértices/normales/caras y sendero con la generación anterior: coinciden. Las 37 colisiones se compararon también directamente con los modelos fuente y las dos calzadas con su generador.

Cada recurso comprueba los parámetros, la ubicación y las fuentes pertinentes. Si cambian o no pueden verificarse, se usa el generador original. Los materiales se siguen configurando en sus nodos. No se redujeron resolución, vegetación decorativa, texturas, edificios o distancias de dibujo.

Para actualizar estos recursos tras editar la geografía, usar `herramientas/medir_carga_salbruma.gd` con una carpeta de salida y `preparar`; `preparar_urbano` actualiza solo Riscabruna. Ejecutar en perfil temporal y sin ventanas, consultando antes si la preparación resulta costosa. El juego puede funcionar sin recursos válidos recurriendo al generador. La exportación final necesita su propia comprobación: si no incluye las fuentes verificables también recurrirá a él.

## Población

| Grupo existente | Cantidad anterior → actual | Radio actual | Separación inicial mínima |
|---|---:|---:|---:|
| ManadaOeste | 5 → 5 | 13,5 m | 5,5 m |
| ManadaEste, fuera de Junco | 5 → 3 | 15 m | 5,5 m |
| UscitasFaros, Albor | 4 → 2 | 15 m | 5,5 m |
| LagartosPoniente, Escariones | 5 → 4 | 14 m | 5,5 m |
| LagartosOriente, Escariones | 5 → 4 | 15 m | 5,5 m |
| LagartosFaros, Escariones | 3 → 3 | 13,5 m | 5,5 m |

Quedan **10 Uscita y 11 Escariones**. Los dos primeros grupos conservan ocho Uscita en el recorrido inicial, suficiente para los siete lomos sin esperar una reaparición. Krabchios sigue con siete; las otras especies no cambian. Total inicial común: 41 → 35.

El radio de aparición se amplió y se comprueba espacio frente a rocas, troncos y límites. La separación corresponde a la colocación: los animales conservan su paseo, no están sujetos a una distancia artificial permanente. La comprobación física encontró las cantidades completas, separación y lugares libres en la muestra realizada; la variación aleatoria puede cambiar los sitios concretos.

Reaparición individual de **180 segundos** conservada. Descansar no la reinicia. Se preservan nombres y claves de manadas; al cargar se conservan los temporizadores de índices existentes y se descartan únicamente los índices retirados por la reducción.

## Cacerías del Domador

| Entrega necesaria | Ejemplar especial | Premio existente |
|---|---|---|
| Pesca bajo asedio, primera de Junco | Uscita | Vínculo de Persecución |
| La última marea, última de Junco | Escarión | Orden de Impacto |
| El testigo silenciado, quinta de Albor | Krabchio | Orden Cegadora |
| Pan para el relevo, quinta de Riscabruna | Desgarracarnes | Orden de Desgarro |

Cuenta la **entrega**, no solo terminar el objetivo. Cada ficha tiene `encargo_de_desbloqueo` editable. La entrega habilita directamente su desafío fijo y lo incorpora al Diario con aviso contextual. No exige nivel para aparecer, avistamiento ni otra cacería. Cada premio conserva su nivel mínimo de uso: 2 para los tres primeros y 3 para Desgarro. Una victoria antes de ese nivel conserva el aprendizaje para utilizarlo después.

Los cuatro puntos físicos y combates especiales existentes se reutilizan, sin duplicarlos ni conceder EXP extra de cacería. Los animales comunes no cuentan. Los especiales vencidos no reaparecen y sus recibos de partidas antiguas se conservan aunque falte el nuevo hito. **Cazador conserva sus requisitos anteriores**, pues este pedido se refiere al Domador.

## Diseños pendientes de revisión

Actualización visual posterior: **Uscita especial v2 y Anómalo aprobados** por el creador. Preparadas ocho vistas individuales en pose neutra, cuatro por variante, con ZIP separados para Meshy. [Láminas, galería y entrega vigente](arte_diseno/fauna/uscita_variantes_20261216/LEEME.md). Los diseños de las otras especies de la tabla siguen siendo propuestas.

Escarión: [lámina comparativa revisada v2](arte_diseno/fauna/escarion_variantes_20261216/LEEME.md) desde el diseño aprobado. Por corrección del creador, especial avejentado con cicatrices en pata delantera y ojo izquierdo blanco; Anómalo rojo/granate. Ambas variantes pendientes de revisión; todavía sin vistas individuales ni 3D.

Sí conviene dar una identidad propia a los especiales y a los Anómalos. La siguiente tabla es una **propuesta**, no nuevo arte aprobado ni modelos producidos:

| Especie | Especial de cacería: diferencia anatómica moderada | Anómalo: dirección visual por revisar |
|---|---|---|
| Uscita | Cornamenta más robusta e irregular, pequeña marca en el pelaje | Patrón de pelaje y cornamenta asimétricos, sin confundirlo con el especial |
| Escarión | Placas dorsales más altas y gastadas | Variación de placas y pigmentación que se lea desde la cámara de juego |
| Krabchio | Cresta del caparazón y una pinza algo más desarrollada | Caparazón irregular con un patrón propio, distinto de la cresta de cacería |
| Desgarracarnes | Plumaje dorsal/espinas más marcados | Distribución y color del plumaje alterados; conservar alas recogidas y apoyos |

Mantener los modelos normales aprobados como base, proporciones compatibles con sus rigs y ninguna alteración a los apoyos para diferenciarlos. Preparar primero una lámina comparativa por especie; después cuatro vistas individuales coherentes para Meshy. La causa narrativa de la anomalía y sus rasgos definitivos siguen abiertos. Los accesorios y tintes/cristales actuales son marcadores de posición. No se generaron imágenes ni modelos ni se gastaron créditos en este pase.

## Validación y archivos

**115 comprobaciones aprobadas** (35 + 42 + 38). Evidencia en [arte_fuente/carga_inicial_20261216](arte_fuente/carga_inicial_20261216/): mediciones, comparaciones exactas y registros. Herramientas de prueba:

- `prueba_hitos_domador.gd`: hitos, entrega frente a objetivo cumplido, niveles, recibos anteriores, Cazador y reducción de índices.
- `prueba_geometria_preparada.gd`: dos calzadas, 37 colisiones, rechazo de datos/fuentes distintos.
- `prueba_carga_y_poblacion.gd`: menú real, selección, cantidades/espacio, cuatro apariciones, guardado y Continuar sin duelos.

Sin errores de script observados en los registros finales. El entorno sigue avisando que no puede leer el almacén de certificados de Windows. La prueba de dos entradas con Domador también informa 75 objetos pendientes al cerrar el proceso; no se ha determinado su origen ni se declara resuelta la liberación de memoria al salir. Las otras dos pruebas y la medición de carga no muestran esa advertencia. El primer ensayo de persistencia preparaba entregas directamente sin conceder sus objetos: se corrigió esa preparación de la prueba antes de comparar el equipo, conservando la recuperación normal de recompensas del juego.

Cambios concentrados en terreno/catálogos preparados, menú inicial, manadas, fichas/progreso/presentación de cacerías y sus pruebas. Ediciones locales a escenas: Salbruma (cantidades/radios y recurso preparado), Junco/Albor (recursos preparados) y Riscabruna/solares (calzadas/colisiones preparadas). `project.godot`, modelos y fuentes originales de arte intactos.

Para probar: cerrar y volver a iniciar el juego normalmente. **No hace falta Nueva partida**; no se tocó el perfil habitual. La revisión visual de la nueva distribución queda para la próxima ejecución autorizada.
