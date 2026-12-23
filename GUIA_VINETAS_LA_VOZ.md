# La Voz: dirección de viñetas acumulativas

**La Voz · cueva progresiva y revisión gráfica V3:** primer llamado con encuadre único e intensidades 0,18/0,48/0,90; respuestas del protagonista sobre negro puro. Revisión gráfica autorizada del menú/nombre, once viñetas, habitación, cámara en bordes, salida/retorno E y recorrido hasta la forja. **51 controles sin ventanas aprobados y 44 verificaciones gráficas funcionales correctas; 22 capturas reales. Aviso de recursos retenidos al cerrar, pendiente.** [Guía y alcance](REVISION_APERTURA_LLAMADO_V3.md) · [galería](arte_fuente/revision_apertura_llamado_v3/index.html). Cámara/puerta no requirieron cambios; mobiliario sigue de prueba. Juego habitual `a0edef3` y partida intactos; sin imágenes nuevas, créditos o publicación remota. Sustituye el tratamiento visual de la primera página anterior; se conservan nombre previo y once viñetas.

**La Voz · nombre previo y once viñetas en copia aislada:** clase/subclase → nombre sobre el mismo fondo → fundidos → seis llamadas/respuestas (dos por fila) → cinco paneles de despertar, ojos y coliseo. Nombre retirado de las viñetas; control inicial en habitación inundada junto al lecho, salida E hacia la posada/forja. Visión posterior al coliseo conservada. **187 controles sin ventanas aprobados**, con guardado previo recuperable, viaje físico y cámara. [Guía](APERTURA_NOMBRE_Y_ONCE_VINETAS.md) · [galería V2](arte_fuente/apertura_nombre_previo_v2/index.html). Habitación de prueba pendiente de revisión gráfica; juego habitual `a0edef3` y partida intactos. Sin debugger, imágenes nuevas, créditos o publicación remota. Reemplaza el nombre en la tercera viñeta y la primera página anterior; antecedentes conservados.

**La Voz · ilustraciones y secuencias jugables en copia aislada:** siete ilustraciones con el Klaimyr aprobado, cueva oscura y Kharzun parda; las dos disposiciones V4 aprobadas ahora se revelan por clic/Enter/Espacio, acumulando paneles con textos interiores. Nombre en el tercer panel, ojos cerrados/abiertos y entrada automática a Kharzun; segunda visión tras el coliseo con retorno al mismo lugar. **152 controles sin ventanas aprobados**, incluidos fallos de guardado y reintentos. [Guía y alcance](VINETAS_ILUSTRADAS_LA_VOZ.md) · [galería de montajes](arte_fuente/vinetas_ilustradas/index.html). Antico pendiente. Juego habitual `a0edef3` y partida intactos; sin revisión gráfica nueva en Godot, créditos Meshy ni publicación remota. Las entradas anteriores de V4 «sin integrar» quedan como antecedentes.

**Corrección vigente V4:** [composición propia para cada visión](arte_diseno/kharzun/vinetas_secuencias_v4/index.html). El creador rechazó que ambas usaran la misma disposición. Primer sueño conservado y segunda visión recompuesta; las páginas comparten reglas de texto/bordes, no una plantilla única. Aún como propuesta visual, sin integración en el juego.

**Composición vigente para revisión V3:** [páginas contiguas](arte_diseno/kharzun/vinetas_secuencias_v3/index.html), según la referencia del creador: texto interior, bordes compartidos y ausencia de cruces entre ventanas. Secuencias V2 conservadas; en la futura revelación se reservan las posiciones desde el comienzo para mantener estable la página. Las notas exteriores de las antiguas láminas V2 eran de producción y no pertenecen a esta nueva página de cómic. Todavía sin integración en Godot.

**Propuesta actual V2, para revisar:** [dos secuencias diagramadas](arte_diseno/kharzun/vinetas_secuencias_v2/index.html) incorporan el pedido de variar escenarios y cerrar el primer sueño con el personaje elegido de ojos cerrados a abiertos. El nombre tras el panel 3 y la composición 3 + 2 son propuestas. No se implementaron; la maqueta V1 inferior se conserva como antecedente.

## Pedido confirmado

Cuando La Voz informa o muestra algo, utilizar cuatro o cinco partes que se revelan de a una y permanecen hasta completar la pantalla. La interacción previa al nombre puede adoptar este formato. Este pedido define el comportamiento; el arte y el montaje adjuntos son una propuesta para revisar.

## Esencia que debe conservarse

Maestro v66 §2.1: origen creador, guía, verdad sin explicación completa, posibilidad de advertir, preguntar e instruir. No es un antagonista. No sustituir su esencia por un narrador omnisciente que explica toda la cosmología ni por una amenaza que obliga a obedecer. La cueva es un lugar de encuentro, no su cuerpo.

Conservar la oscuridad, profundidad indeterminada, reflejo marfil/frío y ritmo pausado ya aprobados. No añadir rostro, ojos, cuerpo divino, símbolos, rayo dibujado, contenido nuevo de la Tableta o adelantos del antagonista. El «no temer» pertenece a la segunda visión.

## Antecedente V1: primera visión propuesta

[Maqueta y lámina](arte_diseno/kharzun/planos_y_vinetas_v1/index.html#voz). Cinco paneles: tres superiores y dos inferiores. El tamaño de los dos últimos deja respirar la roca y la profundidad. Cada panel se revela suavemente por una acción del jugador; los anteriores permanecen. Dos pausas de silencio completan el montaje sin agregar hechos.

1. Cueva distante: La Voz, «Escucha».
2. Reconocimiento de la entrada: respuesta fuera de plano, «¿Quién está ahí?».
3. Reflejo profundo: La Voz, «Te he llamado».
4. Roca revelada: silencio, tiempo de mirar.
5. Profundidad del túnel: silencio; se habilita el nombre al completar la página.

Después del nombre: «Me llamo…» y luego «Hay algo que debes ver». Se mantienen los textos aprobados. Si se quiere información histórica nueva antes del nombre, sus escenas y palabras todavía requieren definirse: no rellenar los paneles con revelaciones inventadas.

## Contrato para la futura implementación

- Cantidad y composición configurables, cuatro o cinco partes; imagen, texto e interlocutor separados para conservar legibilidad y localización.
- Avanzar por clic/teclado/mando; impedir doble avance accidental. No avance automático de respuestas ni cierre prematuro de la página completa.
- Las viñetas anteriores conservan contenido y posición; no reemplazarlas con un carrusel.
- Mantener el nombre obligatorio, validación, confirmación única y punto de recuperación de la primera visión. Un fallo de guardado no se debe presentar como confirmado.
- No repetir el origen en partidas que ya entraron a Salbruma. Los estados nuevos deben ser opcionales/compatibles con el formato actual.
- Texto sobre fondo local de contraste, sombra discreta, sin oscurecer el texto hasta hacerlo ilegible; comprobar al menos 1280×720 y ventana pequeña al implementarlo.
- Pausa por pérdida de foco, lectura sin límite de tiempo y respeto por reducción de movimiento. La resonancia no se dispara por cada letra o cada pulsación.
- Terminar la página por acción del jugador y conservar el fundido al siguiente escenario; las viñetas no sustituyen la exploración de Kharzun.
- El formato aplica a futuras intervenciones informativas o visiones. No reescribir todos los diálogos actuales ni inventar respuestas para hacerlo encajar.

## Estado real

Maqueta HTML independiente: permite revelar paneles, completar página y probar un nombre en memoria; no guarda ni modifica una partida. El arte nuevo toma como referencia `interfaz/menu/arte/cueva_abisal_siluetas_v3.png`, que permanece intacto.

La primera visión de Godot todavía usa la escena aprobada anterior. No se cambió su ejecución, menú, guardado o autoguardado en este pase. Verificación estática de los archivos aprobada; sin navegador/editor/debugger o pruebas del juego. Prompts y procedencia junto a las láminas. Sin créditos Meshy.
