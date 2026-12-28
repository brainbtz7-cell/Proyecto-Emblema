# Carga inicial de Salbruma · revisión aislada

## Estado

La optimización de animaciones remotas ya está en el **juego principal**, commit `7b9f5f6`, respaldo `codex/respaldo-animacion-8379106`. Se verificaron 80 controles de poses y el arranque del principal; partidas, proyecto y accesos conservaron sus SHA-256. Mismo acceso «Proyecto Emblema - Jugar».

Esta revisión posterior midió la carga inicial **en la copia aislada**. No redujo polígonos ni alteró los modelos. Tampoco incorporó todavía un nuevo sistema de carga: es un diagnóstico con prioridades verificadas.

## Qué tarda

Tres ejecuciones independientes sin ventanas, con perfiles temporales y recursos nuevos para cada proceso:

| Medición | Lectura de recursos | Construcción y preparación diferida | Total observado |
|---|---:|---:|---:|
| Base | 10,57 s | 14,57 s | 25,14 s |
| Funciones medidas | 8,85 s | 12,71 s | 21,56 s |
| Dependencias separadas | 8,79 s | 12,57 s | 21,36 s |

Son mediciones de ingreso directo a Salbruma; no prueban una mejora ni equivalen a la espera visible desde el menú. El cargador actual ya lee recursos con un trabajador y puede solapar esa lectura con las viñetas. La construcción de nodos y su preparación todavía se ejecutan en el hilo principal. El backend sin ventanas tampoco incluye compilación de shaders ni primera presentación de GPU. Los 52 s observados en la revisión gráfica anterior no se comparan directamente con estos totales.

## Trabajo repetido confirmado

Medición dentro de funciones síncronas; cada tiempo incluye sus llamadas internas y no debe sumarse de nuevo con el de sus padres:

| Trabajo | Tiempo medido |
|---|---:|
| Repartir el césped procedural existente | **4,76 s** |
| Preparar Riscabruna | **2,07 s** |
| Preparar el acabado de Albor | **1,07 s** |
| Construir elementos continentales | **1,06 s** |
| Preparar el acabado de Junco | 0,50 s |
| Preparar apoyos de patas, 35 figuras de fauna | 0,50 s |
| Preparar los nuevos detalles costeros | **0,13 s** |
| Preparar clips del protagonista y su copia | 0,04 s |

El césped relevante es `mundo/salbruma/pasto_de_salbruma.gd`: vuelve a recorrer su cuadrícula, consultar suelo/caminos, aplicar exclusiones y armar grupos al ingresar. No es un cambio de geometría de los modelos descargados.

La fauna ya reutilizó seis plantillas de apoyo para 35 figuras en esta ejecución. No resulta el primer objetivo de optimización de carga frente a la siembra del césped. Los terrenos principales de Salbruma, Junco y Albor confirmaron **geometría preparada válida**; se conserva ese trabajo anterior.

## Lectura de dependencias

El desglose conserva referencias a lo ya leído para evitar duplicar recursos:

| Primera lectura de la cadena | Tiempo |
|---|---:|
| Escena del protagonista | 1,74 s |
| Escena de Riscabruna | 1,73 s |
| Escena del Escarión | 0,79 s |
| Script principal de Salbruma y sus precargas | 0,77 s |
| Escena del Uscita | 0,60 s |
| Albor | 0,37 s |
| Junco | 0,36 s |

Estos valores corresponden a la primera cadena cargada, incluidos sus recursos compartidos; no son el coste aislado de cada archivo ni pueden trasladarse sin más a otro orden de carga. El motor registró alrededor de 2,2 GB de memoria estática en la muestra: no es una medición de toda la memoria de Windows ni de VRAM.

## Prioridad recomendada sin reducir polígonos

1. **Guardar el reparto del césped ya calculado.** Conservar exactamente semillas, matrices, colores, exclusiones, alcances y metadatos usados por las vistas de los pueblos y las dunas. Validar el resultado contra suelo, caminos, edificios y desvíos; si cambian, usar el generador actual. Es el trabajo repetido más costoso medido y permite conservar la misma imagen.
2. **Preparar o diferir decoración de regiones lejanas.** Riscabruna se lee y construye antes de llegar allí. Separar sus visuales de controladores y datos persistentes requiere conservar las rutas de NPC, misiones y guardados; no resolverlo quitando nodos indiscriminadamente.
3. Mantener el cargador con trabajador ya existente. Segmentar recursos grandes o anticipar su lectura puede ayudar a la espera de archivos, pero no sustituye la reducción del trabajo síncrono de construcción.

No se aplicó todavía ninguna de estas nuevas medidas. No se cambiaron clases, combates, fauna, cantidades, recompensas o guardado durante el diagnóstico.

## Integridad y reproducción

- Instrumentación temporal sobre 14 scripts, con respaldo previo y restauración exacta por SHA-256. No se instrumentaron scripts de terreno que invalidarían su geometría preparada y falsearían la medición.
- Los tiempos entre `node_added` y `ready` se conservaron como traza del orden de preparación; incluyen esperas y no se usan como tiempos exclusivos de CPU. La tabla anterior usa cronómetros dentro de las funciones, después de sus esperas.
- Se descartó un primer ensayo de instrumentación por mezcla de indentación. Se restauró íntegro y se repitió respetando la indentación original; el principal no recibió esos cambios temporales.
- Las tres mediciones aceptadas terminaron con `CARGA_INICIAL_FINAL`, sin errores ni avisos del motor. Perfiles temporales, sin leer la partida habitual.
- Los 25 archivos del paquete costero siguen idénticos por SHA-256 en principal y aislada. Se conservan todas las mallas y UV aprobadas.
- `herramientas/diagnostico_carga_inicial.gd`, `--salida=...`: lectura y preparación. `--id=recursos` separa las dependencias directas.
- `arte_fuente/carga_inicial_salbruma/resumen.json`: cifras y comprobaciones.
- Fuentes, respaldos y registros completos: `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/CargaInicialSalbruma`. La instrumentación temporal no debe ejecutarse en el principal.

Sin publicación remota. La optimización de animaciones está incorporada; el siguiente ajuste de carga propuesto es precalcular el reparto del césped, conservando la geometría y el resultado visual.

## Reutilización exacta de la siembra

Comparación en la copia aislada con cuatro ingresos directos a Salbruma, sin ventanas y con perfiles temporales. El generador anterior tardó 27,26 s y 25,88 s. La siembra precalculada tardó 19,28 s y 17,34 s para el mismo ingreso, con 0,15 s en preparar el césped. Las 161.821 matas y los 944 lotes coincidieron por huella binaria de matrices, tonos, posiciones y alcances.

El recurso de Salbruma guarda la siembra aprobada para el primer ingreso. Ante cambios en máscara, alturas, configuración o exclusiones, se usa el generador y se conserva el resultado en el perfil local. El archivo lleva una firma de las entradas y una comprobación de integridad. Las pruebas no miden el primer cuadro con GPU.

Esta etapa queda guardada por separado de la renovación de vegetación que pidió el creador después.
