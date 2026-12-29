# Apertura: nombre previo, once viñetas y habitación

**Orden vigente en el juego principal.** La segunda página de la apertura conserva las dos cartelas de la cueva y los ojos cerrados del Portavoz. En los dos últimos lugares se ven el coliseo y luego la mirada roja. La visión posterior al coliseo anticipa la salvación justo después de volver a mostrar esos ojos. [Segunda visión](SEGUNDA_VISION_APROBADA.md).

**La Voz · cueva progresiva y revisión gráfica V3:** primer llamado con encuadre único e intensidades 0,18/0,48/0,90; respuestas del protagonista sobre negro puro. Revisión gráfica autorizada del menú/nombre, once viñetas, habitación, cámara en bordes, salida/retorno E y recorrido hasta la forja. **51 controles sin ventanas aprobados y 44 verificaciones gráficas funcionales correctas; 22 capturas reales. Aviso de recursos retenidos al cerrar, pendiente.** [Guía y alcance](REVISION_APERTURA_LLAMADO_V3.md) · [galería](arte_fuente/revision_apertura_llamado_v3/index.html). Cámara/puerta no requirieron cambios; mobiliario sigue de prueba. Juego habitual `a0edef3` y partida intactos; sin imágenes nuevas, créditos o publicación remota. Sustituye el tratamiento visual de la primera página anterior; se conservan nombre previo y once viñetas.

Revisión en `codex/ajustes-companeros-20261217`, base `f0d22a9`. La solicitud nueva reemplaza el nombre dentro de la viñeta y el montaje anterior del primer sueño. El Documento Maestro v66 conserva su redacción histórica; no se modifica.

## Flujo confirmado por el creador

Clase y subclase → **Continuar** → **Elegí tu nombre**, con el mismo fondo de la cueva, tipografía y botones con niebla → **Empezar aventura** → fundidos existentes → sueño.

Primera página, seis viñetas rectangulares contiguas: dos por fila, lectura izquierda/derecha y luego siguiente fila:

| Viñeta | Interlocutor | Texto |
|---|---|---|
| 1 | La Voz | `{nombre}.` |
| 2 | Protagonista | ¿Eh? |
| 3 | La Voz | `{nombre}.` |
| 4 | Protagonista | ¿Quién anda ahí? |
| 5 | La Voz | `{nombre}.` |
| 6 | Protagonista | ¿Qué quieres de mí? |

Segunda página: 7, «Hay algo que debes ver»; 8, «¡Despierta!»; 9, ojos cerrados; 10, ojos abiertos; 11, coliseo. Disposición propia: dos paneles superiores de cueva, retratos coincidentes al medio y panorama del coliseo abajo. Las dos primeras tienen texto interior; las otras tres son silenciosas.

Cada panel requiere clic, Enter o Espacio y se revela gradualmente; los anteriores conservan su posición. La página completa espera otra interacción antes del cambio con fundido. Después de la viñeta once y su cierre confirmado empieza el juego en la habitación, junto al lecho. La imagen del coliseo pertenece a la visión y no teletransporta al jugador allí.

La visión posterior a ganar el coliseo, con «No temas», conserva sus cinco paneles y su composición anterior. No se confunde con la segunda página del sueño inicial. Antico sigue pendiente.

## Habitación y continuidad

Habitación inundada asociada a la posada existente de Kharzun. Materiales de piedra/arcilla y ambiente pardo; cerramiento, lecho, esterilla, mesa y banco originales. Dimensiones y mobiliario son una primera adaptación de prueba, no un diseño arquitectónico nuevo aprobado. Punto inicial y llegada exterior editables en `ajustes_kharzun.gd`.

Puerta por E con el viaje/fundido existente: sale a la calle frente a la posada y permite regresar. Cámara interior con colisión de muros, vuelta a la cámara exterior al salir y objetivo de buscar al forjador. La forja mantiene su cámara seca y el resto de calles conserva caminar/nadar. El interior se construye separado técnicamente del exterior, con perfiles propios; el controlador global permanece intacto.

Solo los comienzos sin una posición previa guardada utilizan el punto inicial de habitación. Las partidas existentes restauran su posición/progreso y las antiguas de Salbruma mantienen su destino. La copia jugable habitual `a0edef3` permanece sin cambios.

## Guardado y ajustes

El nombre se valida con el mismo criterio que antes (normalización, hasta 24 caracteres), pero se confirma antes de iniciar el sueño. La partida existente pide confirmación de reemplazo después de elegir el nombre. `Guardado.iniciar_nueva_partida` guarda primero un comienzo válido; si falla, restaura la identidad y sistemas anteriores. Conserva la copia de respaldo del archivo previo, en lugar de borrarlo antes de escribir.

`interfaz/menu/eleccion_de_nombre.gd` organiza el paso nuevo. `paginas_vinetas.json` concentra las tres composiciones, recursos, textos y cartelas. El lector compartido acepta el número de paneles del manifiesto y sustituye `{nombre}` con el nombre guardado. El campo y la respuesta de identidad se retiraron del lector. Tiempos existentes conservados; nuevo fundido entre páginas editable de 0,8 s.

Reutiliza las siete ilustraciones aprobadas de la entrega anterior: no se generaron imágenes nuevas ni se utilizaron Meshy o créditos. Galería versionada en [apertura V2](arte_fuente/apertura_nombre_previo_v2/index.html); los montajes anteriores permanecen como antecedentes reproducibles con su manifiesto congelado.

## Verificación

187 controles sin ventanas: 42 de viñetas, 20 del nombre/guardado previo, 49 de Kharzun y habitación, 8 de integración desde el menú y 68 del menú existente. Incluyen clic/Enter real, orden de las once viñetas, texto dentro de los paneles a tres resoluciones, guardado fallido y reintento, respaldo previo, puerta alcanzable y viaje por E, apoyo físico, cámara interior/exterior, circuito posterior y restauración de partidas.

Perfiles temporales y marcadores finales comprobados. [Registros](arte_fuente/apertura_nombre_previo_v2/verificacion/resumen.json). Las ilustraciones y montajes se inspeccionaron como imágenes; no se abrió juego, editor o debugger. El acabado y encuadre de la habitación quedan pendientes de revisión gráfica dentro del motor, y no se comprobó exportación empaquetada. La victoria del comprobador de coliseo es controlada, no una prueba de balance.

Para probar: `Probar_Kharzun_Aislado.cmd` → Nueva partida. Utiliza el perfil propio de la copia aislada. No hubo traslado al juego habitual, cambios al Documento Maestro ni publicación remota.
