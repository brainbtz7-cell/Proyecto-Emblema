# Bandido robusto aprobado · integración jugable

**Actualización 30/11:** el capitán ya tiene su propio jefe ocre 11, elegido por el creador, sin sustituir al robusto común. Ver **CAPITAN_KLAIMYR_OCRE.md**. Las menciones al capitán provisional de este informe describen el estado histórico del 29/11. El preparador Blender se extrajo a rig_klaimyr.py y las poses de torso/brazos son sustituibles; el robusto mantiene sus archivos de malla y movimiento.

29/11/2026. Pedido del creador: comenzar con un enemigo completo a partir del robusto aprobado y revisar las misiones activas/desbloqueos. La auditoría de misiones está en **REVISION_MISIONES_SALBRUMA.md**.

## Qué se incorpora

Los asaltantes comunes de **Caleta de las Redes Rotas** y los tres de la emboscada usan ahora la referencia **12 · Bandido robusto de manos vacías**, con el cuerpo, rostro, ropa, pigmentos y cola del estudio aprobado. No es una variante del Portavoz ni un modelo nuevo reconstruido por semejanza.

Se creó una copia jugable del estudio con **24 huesos** y pesos editables. La piel conectada utiliza difusión de pesos en Blender; crestas, ojos, garras y aletas siguen sus huesos correspondientes, y la ropa tiene asignaciones propias para que no se estire desde el cinturón hasta la mano. El archivo y GLB estáticos aprobados permanecen idénticos:

- Fuente original: Git `b245b16f25d1bd81b7183b8a897e1f2dcd2774f9`.
- GLB original: Git `5b0ea747db7d33dbfc9ee2ddff1a9a5e6ed31e19`.

La copia reduce densidad antes de asignar pesos. Conserva la forma aprobada para esta integración de prueba; todavía no es una retopología final ni una promesa de rendimiento en todos los equipos. Su escala visual de presentación es 0,92, editable e independiente de la cápsula; no establece una altura canónica.

## Animaciones y reglas

- Reposo con respiración y movimiento leve de cola.
- Marcha por apoyo/recuperación con IK de dos segmentos, flexión de rodillas, planta orientada y ajuste limitado al relieve. El ritmo utiliza la velocidad real del cuerpo.
- Golpe **sin arma**, con anticipación, extensión del brazo, giro del tórax y recuperación. No se agrega espada ni se reutiliza una estocada del Portavoz para este diseño de manos vacías.
- Guardia con brazos articulados y lectura de carga según la intención existente.
- Reacción al daño/esquiva y derrota por descenso de pelvis/flexión con pies apoyados. Las poses se restauran al terminar el encuentro.

Las animaciones son **procedurales en Godot**, no clips horneados en el GLB. Los gestos existentes sincronizan anticipación/contacto/recuperación; no se ejecuta un segundo cálculo de daño. Se conserva la cápsula de 1,8 m, detección, velocidad, nivel hostil, 16 PV, reglas del encuentro, recompensas y claves de baja. El cuerpo físico no se traslada para mostrar un golpe: el gesto mueve únicamente el visual como antes.

El combate contra humanos todavía usa el motor anterior. Esta integración visual no migra fichas ni magnitudes al motor v2. El **capitán** conserva expresamente su marcador propio, para no convertirlo sin revisión en el mismo bandido ni dejar sus placas antiguas flotando sobre el rig. Los otros diseños del catálogo siguen separados hasta preparar sus rigs y animaciones particulares.

En CriaturaDePrueba se añadió un visual PackedScene opcional: sustituye el hijo Modelo al iniciar, sin cambiar sus referencias públicas ni los identificadores de aparición. El modelo histórico sigue disponible al dejar ese campo vacío. El protocolo de animación es opcional; la fauna y el Portavoz conservan sus animadores.

## Probar y editar

Cerrar una instancia anterior y abrir **Jugar_Proyecto_Emblema.cmd → Continuar**. Seguir la ribera desde Junco hacia el norte hasta la Caleta y acercarse a un robusto: **E → Enfrentar Klaimyr**. Si sus puntos ya están derrotados, descansar dentro de una taberna para reponerlos. No hace falta borrar el progreso.

| Archivo | Uso |
| --- | --- |
| `arte_fuente/estudios_klaimyr/bandido_robusto_jugable.blend` | Copia nativa con rig y pesos editables; referencia original conservada. |
| `arte_fuente/estudios_klaimyr/bandido_robusto_jugable.json` | Procedencia, hash original, densidad y comprobación de pesos. |
| `herramientas/blender/preparar_bandido_jugable.py` | Derivación reproducible desde la fuente aprobada. Sobrescribe solo la copia jugable y su GLB. |
| `personajes/modelos/klaimyr/bandido_robusto_jugable.glb` | Malla con piel y esqueleto; importador existente de colores. |
| `personajes/modelos/klaimyr/bandido_robusto_jugable.tscn` | Visual reutilizable, orientación y escala de presentación. |
| `personajes/figura_bandido_robusto.gd` | Marcha/IK y poses articuladas. Paso, altura, ajuste al suelo, cola e intensidad visual exportados. |
| `fauna/criatura_de_prueba.gd` | Instancia visual opcional y delegación de movimiento; reglas conservadas. |
| `personajes/asaltante_klaimyr.tscn` | Selecciona el robusto jugable para los asaltantes comunes. |
| `personajes/capitan_klaimyr.tscn` | Conserva el modelo provisional del capitán. |
| `efectos/gestos_de_combate.gd`, `interfaz/combate_de_prueba_legacy.gd` | Enlaces visuales opcionales, con tiempos/contactos existentes y restauración al cerrar. |
| `herramientas/prueba_bandido_jugable.gd` | Rig, pigmentos, escala, apoyos, poses, copia independiente, contacto único y cuerpo físico. |

Cambiar pesos manualmente en la copia nativa requiere exportarla de nuevo; no ejecutar el generador encima de una edición que se quiera conservar sin guardarla aparte. No se modificaron escenarios grandes, project.godot, el protagonista ni Documento Maestro. Sin instalaciones, assets externos o publicación remota.

## Verificación y límites

La revisión GPU incluye las ocho apariciones reales, 24 huesos, materiales/piel, escala, copias independientes, marcha, guardia, golpe, reacción, derrota y retorno. Las capturas de detalle usan la misma cámara orbital centrada temporalmente en el enemigo para examinarlo; no cambian el encuadre de producción. El ciclo de Caleta también se comprueba desde la cámara y el combate reales.

Se detectaron y corrigieron durante QA un estiramiento de torso, una escala doble en la exportación de la piel y la caída que hundía los pies. La inspección visual complementa las comprobaciones de poses finitas; no se presenta la mera existencia del esqueleto como validación artística.

Registros/capturas en `../BandidoJugable`: poses `01b_robusto_reposo.png` a `07_derrota.png`, encuentro real en `CicloCaleta`, y auditoría de misiones en JSON. Siguen pendientes retopología/UV finales, pulido de pesos/dedos y revisión del movimiento por el creador. El capitán, otras variantes y la migración humana a v2 mantienen sus frentes separados.

Resultados: **27/27** del robusto en GPU, **54/54** del ciclo real de Caleta/audio, **369/369** de desbloqueos, **50/50** del Portavoz/armas y **39/39** del ciclo de combate/descanso. Geometría deformada medida en la pose inicial: altura aproximada 1,87 m de presentación, coherente con la escala elegida. Se mide la piel deformada, no solamente el AABB de sus vértices antes del skinning.

Movimiento/cámara/agua y encargo de siete Uscita con entrega completos en GPU. Importación sin ERROR/WARNING y lanzador `/comprobar` correcto. Algunas herramientas headless anteriores conservan la advertencia heredada de cuatro ObjectDB al cerrar; no aparece en la prueba nueva del robusto ni en el ciclo GPU de Caleta. Los guardados de pruebas son temporales, la partida personal solo se leyó para la auditoría y las fuentes aprobadas conservan sus hashes.

## Hocico acortado · 30/11/2026

El nuevo pedido explícito para todos los Klaimyr modifica el hocico del estudio y de la copia jugable sin reconstruirlos. Los hashes de preservación anteriores describen el antecedente previo a esta corrección autorizada. Pesos, rig, cuerpo, ropa, colores y golpe sin arma intactos; imágenes de referencia conservadas. Ver **HOCICOS_KLAIMYR.md**.

## Reparto de comunes ampliado · 30/11/2026

El creador elige continuar con variantes/animaciones. El robusto de manos vacías se conserva como diseño de los puntos 0 y 7 de Caleta; comparte las ocho apariciones con otros seis diseños, sin cambios de cápsulas/estadísticas/encargo. Sus mallas y animador no se regeneran. Las variantes con arma reutilizan su marcha/reacciones/derrota; la prueba del robusto ahora selecciona expresamente uno de sus puntos. Ver **VARIANTES_KLAIMYR_ANIMADAS.md**.
