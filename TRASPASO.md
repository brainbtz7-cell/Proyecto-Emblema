# Traspaso — Proyecto Emblema (prototipo en Godot)

**Diálogos de Junco, Albor y el Bardo incorporados al principal.** Los vecinos tienen saludos y reacciones propios. Albor conserva los tres testimonios y el mismo avance de la investigación. El Bardo usa francés breve, y la revelación de La Voz sigue ligada a aceptar su compañía. Arranque y 11 controles de diálogo pasaron sin ventanas. Respaldo codex/respaldo-dialogos-f51652c.

**Origen, encargos y Domador incorporados al principal.** Brillo de portada del 10 % y logo delante de la cueva. Selección de Origen con el texto aprobado de Kharzun y el Portavoz en reposo. Misión dorada de llegada a Junco, diálogos revisados e indicadores de tablón con prioridad de entrega. Atajos A, D y 1–4. Rescate automático, nombre persistente del Whiskerwolf y Rastreo en el comando principal. Arranque y 54 controles en el principal con perfiles temporales. Partidas y acceso conservados. Respaldo codex/respaldo-menu-domador-945af96.

**Vegetación y carga de Salbruma incorporadas al principal.** Siembra precalculada, palmeras de playa y reemplazo de césped y rocas costeras con las mallas recibidas. El arranque y el ingreso a Salbruma pasaron en el principal con perfil temporal. Partidas y accesos conservados. [Mediciones y colisiones](VEGETACION_COSTERA_SALBRUMA.md). Respaldo codex/respaldo-vegetacion-7b9f5f6.

**Optimización de animaciones incorporada al principal:** habitantes remotos conservan su última pose y reanudan sus gestos al acercarnos. Misiones, física y geometría conservadas. **80 controles y arranque correctos en el principal**, tras 187 controles y comparación gráfica en aislada; partidas y accesos idénticos por SHA-256. Respaldo `codex/respaldo-animacion-8379106`. [Diagnóstico y medición](RENDIMIENTO_SALBRUMA.md). Costa recibida conservada. Sigue revisar la carga inicial únicamente en la copia aislada, sin reducir polígonos. Sin publicación remota.

**Costa de Salbruma incorporada al juego principal:** dos puentes nuevos, bordes de piedra, tres dunas, arena continua y pastos recibidos. Mallas originales conservadas, sin reducir polígonos. **82 controles y arranque correctos en el principal**, tras 189 controles y revisión gráfica en la copia aislada. Partidas y accesos conservados por SHA-256; respaldo `codex/respaldo-costa-1d5dd16`. [Detalles y galería](COSTA_RECIBIDA_SALBRUMA.md). Mismo acceso «Proyecto Emblema - Jugar». Se continúa el diagnóstico de lentitud exclusivamente en la copia aislada. Sin publicación remota.

**Guardias, ataques y NPC incorporados al principal:** nueve estilos de armas adaptados a los clips disponibles, recuperación suave de cortes pesados, separación visual de cuerpos y encuadre por encima del HUD. Veterano y Forjador recibidos conectados a Kharzun; el Veterano usa su conversación y un ataque adaptado. **464 controles aislados, 307 principales y arranque correctos; 61 controles gráficos**, incluidos diálogo, forja y duelo normal hasta victoria. Mismo acceso «Proyecto Emblema - Jugar», partidas y accesos conservados por SHA-256, respaldo `codex/respaldo-armas-npcs-25e99fe`. [Detalles y galería](ARMAS_Y_NPCS_RECIBIDOS.md).

**Escenario: decisión vigente del creador.** Se canceló la reducción de casas, árboles y pastos; el creador se encargará de sus polígonos. El lote fue detenido y sus cambios retirados. Los estáticos rechazados quedaron fuera del proyecto; no reanudar ni integrar esos resultados. Se conservan los recursos y recorridos anteriores de Junco y Albor.

**Corte lateral y guardia del látigo incorporados al principal:** movimiento de cadera contenido, muñeca nativa, mano izquierda libre y mango ligado a la palma. Correa fuera del torso animado, longitud simulada conservada y encuadre sobre el HUD. **433 controles aislados, 182 principales y arranque correctos; 52 controles gráficos previos**, incluido duelo real hasta victoria/regreso. Mismo acceso «Proyecto Emblema - Jugar», partidas intactas y respaldo `codex/respaldo-latigo-da12678`. [Detalles y capturas](LATIGO_CORTE_Y_GUARDIA.md). Sin cambios de daño, Rastreo o desbloqueos; sin créditos ni publicación remota.


**Instrucción, marcha y cámara corregidas e integradas al principal:** aspirantes14/16PV; Veterano22PV y d4+1; cuatro explicaciones al terminar el diálogo inicial. Superficie de Kharzun23m. Marcha3m/s elegida por el creador y pasos calibrados; carrera7,81m/s y nado conservados. Cámara sumergida anclada a cintura real, con retorno suave. **231 controles aislados y 86 en el principal, más arranque, correctos**, todos sin ventanas. Partidas y accesos conservados; respaldo `codex/respaldo-instruccion-marcha-3e80fce`. [Guía y límites](AJUSTES_INSTRUCCION_MARCHA_Y_CAMARA.md). Nuevas guardia/animaciones de ataque pendientes de los clips del creador.


**Segunda visión, fundido y modelos recibidos integrados al principal:** mismo acceso «Proyecto Emblema - Jugar»; seis viñetas con avance gradual, cartelas fuera antes del zoom y Antico/El Marcado con animaciones originales ajustadas. Quemadura del Marcado en el pecho, sin la marca provisional del cuello. **408 controles y arranque correctos en el principal**, tras 37 controles gráficos de modelos/encuentro y 55 de visión en la copia aislada. Partidas, proyecto y accesos conservados por SHA-256; respaldo `codex/respaldo-vision-modelos-a833895`. [Cómo probar, capturas y límites](INTEGRACION_SEGUNDA_VISION_Y_MODELOS.md). Las entradas anteriores que dejan este lote pendiente son antecedentes. Sin créditos ni publicación remota.


**Aliento revisado visualmente y correcciones incorporadas al principal:** tres trazos por encima del peto, orientación frontal aprobada y sin residuos de la cartela; inversión exacta en El Marcado provisional. Reposo, marcha, carrera, ataque, arena y salvación/despertar comprobados con figuras reales. **131 controles gráficos en la copia aislada y 58 ligeros más arranque en el principal**, sin errores; ocho capturas finales. [Galería y alcance](ALIENTO_REVISION_VISUAL.md). Partidas, perfiles y accesos conservados por SHA-256; base `3ecc8fc` respaldada. Ventanas cerradas. Sigue preparar perspectivas de personajes ya aprobados para Meshy; después diseñar Antico, Veterano y habitantes. Título y trama conservados. Las entradas inferiores que dejan las correcciones aisladas son antecedentes. Sin créditos ni publicación remota.


**Revisión visual de Aliento completada en copia aislada:** corregidos peto que ocultaba dos trazos, lectura reflejada del Portavoz y dos residuos de la cartela sobre la piel del Marcado. Tres trazos legibles, misma inversión exacta, pesos conservados y luz que se apaga al despertar. **131 controles gráficos y 58 ligeros, más arranque, correctos**; ocho capturas finales sin editar. [Galería, alcance y límites](ALIENTO_REVISION_VISUAL.md). El Marcado sigue provisional; próximos pasos: perspectivas de diseños aprobados para Meshy, luego diseñar Antico, Veterano y habitantes. Ventanas cerradas. Principal `3ecc8fc` sin editar durante la revisión; correcciones preparadas para el traslado. Sin créditos ni publicación remota.


**Integrado al juego principal por autorización del creador:** Aliento en Portavoz y su inversión exacta en El Marcado provisional, prólogo ampliado con actividades/Veterano/forja/pruebas, viaje en cómic, salvación, denuncia y huida hasta Salbruma N2. Rescate único del Whiskerwolf para Domador; el Uscita especial mantiene el desbloqueo de su ataque coordinado. **165 controles y arranque correctos en el principal**, sin ventanas nuevas. Partidas, respaldos y accesos conservados por SHA-256; mismo acceso «Proyecto Emblema - Jugar». [Cómo probar y respaldo](INTEGRACION_PROLOGO_Y_ALIENTO.md) · [Marca y límites](MARCA_ALIENTO_PERSONAJES.md). Principal local `3ecc8fc`; base estable `d677ed4` conservada. La revisión visual previa del prólogo no incluye las marcas nuevas; título y segunda visión sin cambios. Las entradas inferiores que dejan la ampliación o las marcas pendientes de traslado son antecedentes. Sin publicación remota.


**Aliento aprobado y aplicado en copia aislada:** Portavoz con marca ligada a los pesos de su piel; El Marcado con el mismo glifo invertido 180° sobre el cuello visible de su figura provisional. Resplandor unido a la salvación, sin pulso permanente ni cambiar el título. **27 controles de marcas y 138 del prólogo/cierre/salvación correctos**, sin ventanas. [Aplicación, ajustes y límites](MARCA_ALIENTO_PERSONAJES.md). Preparado para incorporar junto con el prólogo ampliado, viaje en cómic, llegada N2 y rescate único del Whiskerwolf. La revisión gráfica anterior no incluye estas marcas nuevas. Principal todavía `d677ed4`; partidas y accesos intactos.


**Revisión visual autorizada del prólogo ampliado completada en copia aislada:** habitación, Veterano, forja, tres pruebas, viaje, tres rondas ante El Marcado, salvación, cierre y Salbruma N2 comprobados con figuras reales. Rescate y seguimiento del Whiskerwolf, sin adelantar el ataque coordinado. Corregidos cámara tapada junto a la forja, rótulos, miradas, cartelas/recortes del cómic y emplazamiento/encuadre del rescate. **131 controles gráficos, 138 ligeros y arranque correctos**; 13 capturas seleccionadas. [Galería, alcance y límites](KHARZUN_PROLOGO_AMPLIADO_REVISION_VISUAL.md). [Umbral, Vínculo y Aliento](arte_diseno/kharzun/marcas_v2/LEEME.md) preparados como alternativas de marca; sin aplicar a pieles o título. Ventanas cerradas; principal `d677ed4`, perfiles jugables y accesos intactos. Sin créditos Meshy ni publicación remota.


**Ampliación del prólogo implementada solo en copia aislada:** Veterano en las calles y elección de motivación; vecino, trabajador, guardia, caja y revisión de equipo antes de los duelos. Reconocimiento tras el coliseo; confirmación antes de cinco viñetas de viaje, encuentro del Desconocido que implica a Antico y continuidad a la posada. La llegada a Salbruma guarda el **nivel 2** junto con el cierre; premios únicos, con recuperación ante fallo. Domador rescata al Whiskerwolf en Bajíos; el Uscita especial conserva el desbloqueo del ataque coordinado. **138 controles ligeros y arranque correctos**, sin ventanas. [Guía, configuración y límites](KHARZUN_ACTIVIDADES_VIAJE_Y_COMPANERO.md). [Ambas marcas y prueba de la E en el título](arte_diseno/kharzun/marcas_v1/propuesta_marcas_y_titulo.png) son propuestas para revisar, sin aplicar al logo ni a las pieles. Pendiente revisión visual en juego; principal `d677ed4`, partidas y accesos sin editar. Sin créditos Meshy ni publicación remota.


**Propuesta de ampliación del prólogo preparada para revisión, sin implementar:** recorrido y motivación con el Veterano; preparación y confección con el forjador; dos vínculos con habitantes y devolución de las pruebas. Incluye aviso antes de partir, cómic de cinco viñetas para reconocer la cueva del sueño, encuentro donde El Marcado confirma que Antico cumplió su parte, Marcas pendientes de diseño y reparto provisional de 100 EXP para subir a nivel 2 al llegar a Salbruma. Recomienda rescate único del Whiskerwolf en la superficie; pendiente confirmar esa opción y si se conserva el ataque coordinado como recompensa de la cacería del Uscita. [Guion, actividades, hitos y decisiones](PROPUESTA_PROLOGO_ACTIVIDADES_CUEVA_Y_COMPANERO.md). Sin cambios al juego principal o código de la copia aislada; sin ventanas o pruebas del juego.

**Cinco módulos recibidos incorporados al principal:** nuevas fachadas de Posada/Forja, pórtico y graderío del coliseo, más pared/bóveda en la cueva. **232 controles y arranque correctos en la carpeta principal**, sin ventanas; partidas, respaldos, lanzador, proyecto y segunda visión actual idénticos por SHA-256. [Cómo probar y respaldo](INTEGRACION_MODULOS_KHARZUN_PRINCIPAL.md). Mismo acceso «Proyecto Emblema - Jugar»; cierre narrativo integrado conservado. Modelos preparados a 102.000 triángulos distintos y PBR 2K/S3TC; apariencia del lote pendiente de revisión gráfica. [Segunda visión: propuesta de seis viñetas](PROPUESTA_SEGUNDA_VISION_MARCADO.md), todavía sin implementar. Las entradas que dejan este lote pendiente de traslado son antecedentes. Base `cb86958` conservada; sin créditos o publicación remota.

**Cinco módulos de Kharzun preparados y comprobados en copia aislada:** pared/bóveda de cueva, fachada de Posada/Forja, pórtico y siete sectores de gradas. 6.727.400 → 102.000 triángulos distintos, PBR 2K/S3TC y colisiones nativas; originales intactos. **232 controles ligeros correctos**, incluidos accesos, apoyo de espectadores, recorrido, cierre y salvación; sin ventanas. [Archivos y límites](MODULOS_KHARZUN_RECIBIDOS.md). Optimización autorizada, secuencial y con dos hilos; pendiente traslado del lote al principal y revisión artística en juego. [Segunda visión: propuesta de seis viñetas con El Marcado](PROPUESTA_SEGUNDA_VISION_MARCADO.md), sin modificar la versión jugable hasta revisar el guion.

**Cierre de Kharzun incorporado al principal por pedido del creador:** el mismo acceso «Proyecto Emblema - Jugar» incluye al Veterano en habitación/posada, denuncia y huida por viñetas y llegada automática a Salbruma, sin salida temporal. **360 controles y arranque correctos en el principal**, sin ventanas; perfil jugable, partida habitual, respaldos, lanzador y proyecto idénticos por SHA-256. [Cómo probar y respaldo](INTEGRACION_CIERRE_KHARZUN_PRINCIPAL.md). Base anterior `564c37c` conservada. Las entradas anteriores que lo dejan aislado son antecedentes. Recuento documental corregido: los ocho marcadores suman 360, no 420. Nuevos módulos recibidos en preparación separada; segunda visión sin modificar, propuesta pendiente de revisión. Sin publicación remota.

**Cierre de Kharzun · revisión visual autorizada completada en copia aislada:** Veterano reposicionado para que la cámara lo muestre completo en habitación y posada; despedida, retorno al coliseo y aviso comprobados. Cartelas y encuadres de denuncia/huida ajustados para dejar visibles los rostros. Llegada automática a Salbruma real con apoyo, movimiento y personaje conservado; sin salida temporal. **42 controles gráficos del recorrido, 13 adicionales del Veterano y 19 capturas seleccionadas**, sin errores o avisos al cerrar, más 98 controles ligeros enfocados posteriores. [Galería y alcance](KHARZUN_CIERRE_REVISION_VISUAL.md). Primera pasada con dos encuadres fallidos corregidos y descartada; ventanas cerradas. Rótulo oculto durante la despedida y restaurado en el coliseo. Principal `564c37c`, lanzadores y partidas intactos. Pendiente conformidad sobre las capturas antes de integrar; carga completa de Salbruma aún mejorable. Sin créditos, sonido nuevo, publicación remota o cambios a Windows.

**Veterano y cierre de Kharzun implementados en copia aislada:** mismo NPC presenta el día de prueba tras la primera visión y advierte de la denuncia al despertar en la posada. Dos páginas de cuatro viñetas, con disposiciones distintas, avance manual y textos interiores, enlazan denuncia/expulsión/huida con Bajíos automáticamente; atajo temporal deshabilitado en este flujo. Diálogos aprobados, acusación genérica, autoridad fuera de cuadro y traslado por elipsis. Guardado por línea/panel y cierre conjunto con destino; personaje conservado sin niveles/EXP extra. **360 controles ligeros aprobados y arranque limpio**, sin ventanas ni mundo completo. [Guía y prueba](KHARZUN_VETERANO_DENUNCIA_Y_HUIDA.md). Juego principal `564c37c`, partidas y lanzadores intactos; revisión visual pendiente antes de integrar. Ilustraciones nuevas con referencias aprobadas; Antico ilustrado provisional, sin nuevo modelo 3D, sonido o créditos Meshy. Las referencias anteriores a denuncia/huida pendientes y salida temporal corresponden al principal o a antecedentes.

**Kharzun integrado al juego principal:** el mismo acceso **Proyecto Emblema - Jugar** abre ahora selección de clase/subclase → nombre → once viñetas → habitación de Kharzun. Incluye forja, dos duelos dentro del coliseo, veterano condicionado, segunda visión y Antico; nado, brújula de objetivos, peces, superficie parda y correcciones V5. **80 controles en la carpeta principal aprobados**, más 19 previos en la copia de trabajo; guardado/recarga real del prólogo y compatibilidad con Salbruma comprobados. [Cómo probar, respaldo y alcance](KHARZUN_EN_JUEGO_PRINCIPAL.md). Nueva partida inicia el prólogo; Continuar conserva el recorrido guardado. Versión anterior `a4c9635` conservada, marcador de actualización retirado, guardados originales sin cambios. Cueva de Antico y continuación del prólogo siguen pendientes. Sin ventanas nuevas, importaciones globales, créditos, publicación remota o cambios a Windows.

**Kharzun · revisión gráfica V5 completada:** 69 verificaciones gráficas aprobadas, tres victorias reales y 23 capturas; nado/cuello, minimapa, puerta E de la forja, gradas/espectadores, peces y superficie parda revisados. Corregidos recortes inválidos del minimapa e interpolación de peces detectados al renderizar. Visión → habitación y carga gráfica de Salbruma con movimiento comprobadas. **20 controles ligeros adicionales aprobados**. [Guía y límites](KHARZUN_REVISION_PROLOGO_V5.md) · [capturas](arte_fuente/kharzun_revision_prologo_v5/index.html). Reparación acotada del acceso principal aplicada en `a4c9635`: espera visible y cargador con cierre limpio; cuatro controles reales y partida sin cambios. Kharzun permanece aislado. Primera carga de Salbruma aún lenta; sin créditos, publicación remota o cambios de Windows.

**Kharzun · correcciones del prólogo en copia aislada:** puerta interior de la forja; brújula con calles, edificios, coliseo y destino de la misión; protagonistas y tres rivales en N1, con Rastreo del Domador reservado a N2. Las dos conversaciones exteriores abren combates dentro del coliseo; veterano visible tras la segunda victoria, orientado a la puerta. Seis niveles de gradas, seis espectadores provisionales, veinte peces pequeños y superficie de agua parda vista desde abajo. Nado local más horizontal, con compensación repartida de mirada. **109 controles ligeros sin ventanas aprobados y arranque limpio**; revisión visual de nado, agua y graderío pendiente de permiso. [Guía, alcance y pruebas](KHARZUN_CORRECCIONES_DEL_PROLOGO.md). Juego habitual `a0edef3`, partida y lanzador conservados. Sin ejecución gráfica, carga de la capital completa, créditos ni publicación remota.

**Viñetas · bordes y entrada actualizados en copia aislada:** sin divisiones hasta que termine de aparecer toda la página; después entra un entramado de bronce envejecido, editable. Primera viñeta del sueño al **segundo de abrir su pantalla** y «Voz en la cueva» desde el primer llamado, hasta la explicación del Bardo. **149 controles sin ventanas aprobados**; lectura, composiciones, fundidos y guardado conservados. [Guía y configuración](VINETAS_BORDES_Y_ENTRADA.md). Sin revisión gráfica nueva, créditos, cambios al juego habitual `a0edef3` o Windows. Sustituye los dos rótulos «...» anteriores.

**Selector de subclase · salto inicial corregido en copia aislada:** primera elección ya no agranda ni desplaza el panel completo. Altura reservada editable y espacio estable para la barra vertical; tercios, textos, foco por teclado y guardado conservados. Fallo reproducido antes de corregir; **183 controles sin ventanas aprobados después**. [Guía y evidencia](SELECTOR_PANEL_ESTABLE.md). Sin debugger, mundo 3D, cambios a la versión habitual `a0edef3` o Windows. Reiniciar `Probar_Kharzun_Aislado.cmd` para probar.

**Kharzun · Antico implementado en copia aislada:** aparece después de la segunda visión, reconoce la Marca y ofrece buscar la supuesta patrulla en la cueva prohibida. Aplazar/aceptar, recordatorio, guardado real y recuperación sin duplicación; sin revelar la trampa ni el nombre de La Voz. **49 controles sin ventanas aprobados y arranque limpio**; pruebas acotadas sin cargar la capital completa. [Guía, textos, configuración y límites](KHARZUN_ENCUENTRO_ANTICO.md). Modelo de figurante provisional; cueva todavía sin acceso, indicada como continuación pendiente. Sin revisión gráfica nueva, créditos, cambios al juego habitual `a0edef3` o a Windows.

**Kharzun · revisión de continuidad sin ventanas:** recorrido implementado revisado hasta la segunda visión y `mision_antico`; **18 controles ligeros aprobados**. Preparado [siguiente bloque propuesto y decisiones abiertas](KHARZUN_REVISION_DE_CONTINUIDAD.md): reconocimiento de la Marca y misión falsa de Antico, todavía sin implementar. Sin cargar mundo 3D ni cambiar escenas o partida. **Overwolf ya autorizado por el creador; pendiente únicamente de confirmación local de administrador**, porque no estaba en la PC. Intento cerrado, dos valores aún en 0, Windows sin cambios. No repetir la solicitud de autorización por chat.

**Recursos y nombre de la presencia · V4 en copia aislada:** cierre de precarga corregido; «...» en los dos primeros llamados y «Voz en la cueva» en el tercero y posteriores, hasta que el Bardo explique el nombre al aceptar su compañía. Revelación persistente, compatible con partidas anteriores. **154 controles sin ventanas y 44 gráficos aprobados; 22 capturas, cierre normal sin errores o avisos.** Vulkan detallado conserva dos referencias de Overwolf a archivos ausentes: reparación de Windows preparada, **sin aplicar y pendiente de autorización**. [Guía y alcance](CORRECCIONES_RECURSOS_Y_NOMBRE_VOZ_V4.md) · [galería](arte_fuente/correcciones_recursos_voz_v4/index.html). Juego habitual `a0edef3`, partida y lanzadores conservados. Sin créditos ni publicación remota.

**La Voz · cueva progresiva y revisión gráfica V3:** primer llamado con encuadre único e intensidades 0,18/0,48/0,90; respuestas del protagonista sobre negro puro. Revisión gráfica autorizada del menú/nombre, once viñetas, habitación, cámara en bordes, salida/retorno E y recorrido hasta la forja. **51 controles sin ventanas aprobados y 44 verificaciones gráficas funcionales correctas; 22 capturas reales. Aviso de recursos retenidos al cerrar, pendiente.** [Guía y alcance](REVISION_APERTURA_LLAMADO_V3.md) · [galería](arte_fuente/revision_apertura_llamado_v3/index.html). Cámara/puerta no requirieron cambios; mobiliario sigue de prueba. Juego habitual `a0edef3` y partida intactos; sin imágenes nuevas, créditos o publicación remota. Sustituye el tratamiento visual de la primera página anterior; se conservan nombre previo y once viñetas.

**La Voz · nombre previo y once viñetas en copia aislada:** clase/subclase → nombre sobre el mismo fondo → fundidos → seis llamadas/respuestas (dos por fila) → cinco paneles de despertar, ojos y coliseo. Nombre retirado de las viñetas; control inicial en habitación inundada junto al lecho, salida E hacia la posada/forja. Visión posterior al coliseo conservada. **187 controles sin ventanas aprobados**, con guardado previo recuperable, viaje físico y cámara. [Guía](APERTURA_NOMBRE_Y_ONCE_VINETAS.md) · [galería V2](arte_fuente/apertura_nombre_previo_v2/index.html). Habitación de prueba pendiente de revisión gráfica; juego habitual `a0edef3` y partida intactos. Sin debugger, imágenes nuevas, créditos o publicación remota. Reemplaza el nombre en la tercera viñeta y la primera página anterior; antecedentes conservados.

**La Voz · ilustraciones y secuencias jugables en copia aislada:** siete ilustraciones con el Klaimyr aprobado, cueva oscura y Kharzun parda; las dos disposiciones V4 aprobadas ahora se revelan por clic/Enter/Espacio, acumulando paneles con textos interiores. Nombre en el tercer panel, ojos cerrados/abiertos y entrada automática a Kharzun; segunda visión tras el coliseo con retorno al mismo lugar. **152 controles sin ventanas aprobados**, incluidos fallos de guardado y reintentos. [Guía y alcance](VINETAS_ILUSTRADAS_LA_VOZ.md) · [galería de montajes](arte_fuente/vinetas_ilustradas/index.html). Antico pendiente. Juego habitual `a0edef3` y partida intactos; sin revisión gráfica nueva en Godot, créditos Meshy ni publicación remota. Las entradas anteriores de V4 «sin integrar» quedan como antecedentes.

**La Voz · V4 con composiciones distintas, para revisar:** el creador corrigió la repetición de disposición entre visiones. Primer sueño V3 conservado exactamente; segunda visión recompuesta con panorámica superior, columna vertical de cueva, advertencia/reacción a la derecha y retorno panorámico inferior. [Comparación y láminas](arte_diseno/kharzun/vinetas_secuencias_v4/index.html). Se mantienen textos interiores, bordes compartidos y revelación acumulativa. Geometrías distintas y sin huecos o superposición comprobadas; solo diseño/documentación, sin integrar en Godot ni modificar partida o juego habitual. Arte esquemático, sin ventanas, pruebas pesadas, créditos o publicación remota.

**La Voz · composición de cómic V3 preparada para revisar:** el creador aceptó las secuencias y pidió la disposición de su referencia: viñetas tocándose, sin atravesarse y textos interiores. Dos páginas de cinco paneles con corte diagonal arriba, franja central y dos paneles inferiores; bordes exactos compartidos, sin huecos o superposiciones. [Láminas y guía](arte_diseno/kharzun/vinetas_secuencias_v3/index.html). Se conserva el cierre de ojos cerrados/abiertos y la revelación acumulativa; los rostros siguen esquemáticos. PNG/SVG y textos comprobados, diez intersecciones geométricas con área cero. Solo diseño/documentación; todavía sin integrar en Godot ni modificar la partida. Sin ventanas, pruebas pesadas, créditos o publicación remota.

**La Voz · secuencias de viñetas V2 propuestas, pendientes de revisión:** dos láminas con cinco encuadres acumulativos cada una. Primer sueño: cueva/llamado → respuesta → nombre propuesto tras panel 3 → rostro elegido con ojos cerrados → mismo rostro abriendo los ojos y enlace a Kharzun. Segunda visión: coliseo → cueva → mensaje de no temer → reacción despierta → retorno al mismo lugar, antes de Antico. [Diagramas, guion y propuestas](arte_diseno/kharzun/vinetas_secuencias_v2/index.html). Rostros esquemáticos; arte final conservará el modelo elegido. Composición, nombre tras panel 3 y frase «No temas» para revisar. Solo documentación/diseño; sin cambios al juego, ventanas, pruebas pesadas, guardado, créditos o publicación remota.

**Kharzun · ambiente submarino añadido en copia aislada:** burbujas ascendentes, 44 grupos de algas originales con corriente suave y sedimento existente. Agua parda conservada; forja seca, accesos y círculos despejados. Presupuesto inicial de 128 burbujas y una malla de hojas, con parámetros editables. **69 controles aprobados** (15 específicos sin ventanas, 15 gráficos y 39 del bloque). [Guía y siete capturas](KHARZUN_AMBIENTE_SUBMARINO.md). Acceso `Probar_Kharzun_Aislado.cmd`; versión habitual `a0edef3` y partida intactas. Ventanas cerradas; sin sonido, assets externos, créditos o publicación remota. Efectos/distribución provisionales; segunda visión sigue pendiente.

**Kharzun · revisión 3D autorizada completada en copia aislada:** circuito forja → dos duelos → arma → coliseo transitado físicamente y tres victorias con acciones reales del motor actual. Fachadas y materiales originales con relieve; forjador apartado del yunque, cámara interior con recuperación de espacio y HUD propio sin referencias a Junco/Isla de pruebas. Agua parda, cámara seca y caminar/nadar conservados. **98 controles aprobados** (50 gráficos de recorrido, 9 de cámara/HUD y 39 sin ventanas). [Guía y veinte capturas](KHARZUN_REVISION_3D.md). Juego habitual `a0edef3` y partida intactos; solo acceso `Probar_Kharzun_Aislado.cmd`. Ventanas cerradas. Arquitectura/habitantes provisionales, mapa local y segunda visión pendientes. Sin créditos ni publicación remota.

**Antecedente · construcción inicial de Kharzun antes de la revisión 3D:** escena 260 × 112 m siguiendo V2; agua/niebla pardas también por corrección del creador, sedimento y algas de borde. Forja seca con viaje E/fundido, dos duelos ordenados, materiales únicos, arma de clase y coliseo individual en el motor actual. Nado al esprintar y retorno al apoyo, local a Kharzun. Nuevas partidas de esta copia enlazan visión/nombre → Kharzun; antiguas conservan Salbruma. **164 controles aprobados sin ventanas**, con recarga real y guardado independiente. [Guía, acceso y límites](KHARZUN_CONSTRUCCION_INICIAL.md). Lanzador `Probar_Kharzun_Aislado.cmd`; juego habitual `a0edef3` intacto. Revisión gráfica completada después; NPC y detalle arquitectónico provisionales. Segunda visión/Antico todavía fuera de este bloque. Sin créditos o publicación remota.

**Kharzun V2 · arcilla y escala de capital:** el creador pidió marrones de arcilla/roca/arena y tamaño comparable con Riscabruna. Comparación comprobada en su implementación: 130 × 115 + 130 × 108 = 28.990 m² de recintos. Propuesta de Kharzun: **260 × 112 m = 29.120 m² (+0,45 %)**, una ciudad continua con el circuito inicial agrupado dentro. [Cuatro láminas revisadas y planos de escala](arte_diseno/kharzun/planos_y_vinetas_v2/index.html). Confirmados además **forja en cámara seca** y **caminar apoyado/nadar al esprintar en calles inundadas**. Medidas/fachadas propuestas para revisar; no agregan encargos o desbloqueos. Viñetas de La Voz conservadas. Sin integración o ejecución de Godot, navegador, créditos ni cambios al guardado; juego estable `a0edef3` intacto.

**Kharzun submarina · planos antes de construir:** el creador aprobó el primer bloque forja/dos duelos/arma de clase/coliseo, pero pidió diagramarlo primero; confirmó que la capital está bajo el agua. Cuatro láminas propuestas (general y A/B/C), plano funcional y maqueta acumulativa de cinco viñetas de La Voz, con el guion aprobado y nombre al completar la página. [Láminas y maqueta](arte_diseno/kharzun/planos_y_vinetas_v1/index.html). Fachadas y montaje para revisión; forja submarina y movimiento/respiración pendientes de definir. A/B/C son sectores de una ciudad continua. Sin integración en Godot, pruebas del juego, ventanas, créditos o cambios al guardado; versión jugable estable `a0edef3` intacta.

**Kharzun · preparación aislada:** revisados Maestro v66 y Misiones y Escenarios. Secuencia confirmada; materiales, enemigos, condiciones y diseño de la capital siguen abiertos. Antecedente: propuesta enviada; el creador la aprobó después, con prioridad de diagramar los escenarios antes de implementarlos. Base de continuidad preparada y **18 controles de recuperación/idempotencia aprobados**, sin ventanas ni pruebas pesadas. [Alcance y fuentes](KHARZUN_PROLOGO.md). Todavía sin escena jugable, conexión al menú/guardado o traslado al juego principal; la versión jugable estable sigue en `a0edef3`.

**Salto y rocas costeras integrados · 19/12/2026:** clip recibido sobre el protagonista aprobado, sincronizado con el salto físico; mezcla congelada corregida y movimiento real de brazos/rodillas comprobado. Dos rocas reducidas a 15.000 triángulos y PBR 2K, colisiones simples y 13 reemplazos en posiciones existentes. **75 comprobaciones sin ventanas aprobadas**, más **43 controles gráficos** (incluyen capturas); sicario y accesos de Albor comprobados en el mundo real. [Guía, pruebas y secuencia](SALTO_Y_ROCAS_COSTERAS_20261219.md). Caminar, correr, nado, manos, armadura, misiones y partida habitual conservados. Reiniciar y Continuar. Kharzun sigue después; sin créditos ni publicación remota.

**Sicario y cierres de Albor · lote costero recibido:** apoyo del sicario corregido para el cayo; vanos falsos de la maqueta exterior sellados, unión norte alineada y disparadores ampliados para salto/nado. Recuperación de guardados atrapados en la maqueta (revisión 10), sin tocar progreso. **26 comprobaciones acotadas aprobadas**, sin mundo completo ni ventanas. [Guía y registro](SICARIO_CIERRES_Y_LOTE_COSTERO_20261219.md). Antecedente: salto y rocas se recibieron e inspeccionaron en este punto; su integración y revisión posteriores están en la entrada superior. Kharzun permanece después de este pase. Sin créditos ni publicación remota.


**Primera visión de La Voz · nombre y título reducido:** primera visión aprobada incorporada tras el negro del menú, sin título ni HUD, con cueva/atmósfera existentes y nombre persistente. Compatible con partidas anteriores; puntos de recuperación y autoguardado de 120 s conservados. Logo aproximadamente 18 % menor. **154 controles aprobados y diez capturas revisadas** en copia aislada. [Guía, pruebas y galería](PRIMERA_VISION_LA_VOZ_20261218.md). **Kharzun pendiente** por pedido del creador; cierre con acceso provisional explícito a Salbruma. Sin créditos, cambios a la partida habitual ni publicación remota.


**EMBLEMA · título aprobado y propuesta del primer llamado · 18/12/2026:** PNG metálico reemplaza Salvation; oro atenuado, proporción conservada y rocas por delante, sin aclarar el fondo. Selector compacto sin superposición. **180 controles y diez capturas aprobados** en copia aislada con perfiles temporales. [Integración y galería](EMBLEMA_TITULO_20261218.md). [Propuesta narrativa basada en Maestro v66](PROPUESTA_APERTURA_LA_VOZ_20261218.md), todavía sin implementar: primera visión, nombre y continuidad hacia el origen Klaimyr. Partida, aventura y fundidos conservados; sin créditos ni publicación remota.


**Salvation · composición por tercios · 18/12/2026:** selector ampliado al ancho útil; elecciones en 1/3 y ficha en 2/3, con encabezados alineados arriba. Niebla ajustada y centrada en las palabras, con área de clic conservada. Título con dos espacios entre letras, fuente actual y ajustes reemplazables. **168 controles aprobados y diez capturas revisadas**, perfiles temporales y autorización gráfica vigente para este frente. [Guía, medidas y galería](SALVATION_COMPOSICION_20261218.md). Flujo, clases, fundidos y partida habitual conservados; reiniciar para ver la actualización. Sin créditos ni publicación remota.

**Salvation · menú progresivo · 18/12/2026:** título visible provisional y letra aproximadamente 20 % menor; opciones abajo/izquierda con márgenes iguales. Clase → ficha y subclase → información completa y Empezar aventura; ocho estilos conservados, diseño adaptable y niebla local sin degradé global. Fundidos consecutivos: menú **1,5 s**, entorno **1,8 s**, negro al menos **0,4 s**; punto preparado para futura narrativa, seguido por la aventura actual. **150 controles aprobados y diez capturas revisadas**, perfiles temporales y permiso gráfico vigente. Continuar, confirmación de reemplazo y partida habitual conservados. [Guía, parámetros y galería](SALVATION_MENU_20261218.md). Sin cambiar nombre interno/ruta de guardado, mundo, clases, combate o HUD. Sin créditos ni publicación remota.

**Albor · relieve y ribera compartidos · 17/12/2026:** suelo continental extendido bajo las casas y misma altura para el recinto/vista exterior; paleta de arena y hierba sin placa rectangular adicional. Cerco perimetral visible, rocas pequeñas separadas y encuentro norte suavizado. Muelle/botes conservan su cota sobre el agua; cayo y siete Krabchio conservados, con canal abierto. **107 controles jugables aprobados y seis capturas revisadas** con permiso gráfico, perfiles aislados y partida habitual intacta. [Guía, archivos y galería](ALBOR_RIBERA_COMPARTIDA_20261217.md). Tres terrenos preparados renovados; sin modificar escenas grandes, misiones, fuentes Meshy o gastar créditos. Revisión completa antes de incorporarla; reiniciar y Continuar. Sin publicación remota.

**Ayuntamiento de Albor · revoque interior · 17/12/2026:** el blanco marfil continúa en los muros completos, el recorte interior y sus remates; se retira de esas superficies la textura marrón de madera. Material mate de grano sutil, editable en `mundo/albor/revoque_marfil.tres` y asignable desde el Inspector. Piso, mobiliario y viviendas conservados. Comprobación breve sin ventanas con perfil temporal: carga de material/scripts y alternancia del cerramiento aprobadas. Sin revisión gráfica nueva, regenerar geometría, créditos o cambios a la partida. Reiniciar y Continuar.

**Albor: accesos, viviendas y leyenda · 17/12/2026:** primera leyenda en la colina al oeste de Marismas (-150,-25), con claro acotado. Cerco continuo alineado con la transición, cierre exterior y viajes de ida/vuelta comprobados; laderas y ramal más suaves. Cinco viviendas ampliadas y visitables, porches transitables y sala cívica actualizada con cerramiento continuo; rocas norte apartadas. **149 controles aprobados y nueve capturas revisadas**, perfiles independientes. Fachadas preparadas con PBR compartido y terreno de Albor preparado; sin regenerar el resto del mundo. [Galería, archivos y límites](ALBOR_ACCESOS_Y_COLINA_20261217.md). Interiores/mobiliario provisionales, sin nuevos servicios ni cambios de misiones, recompensas o guardado. Preparado en copia aislada antes de incorporar el conjunto; reiniciar y Continuar. Sin créditos ni publicación remota.

**HUD, laúd y pasos · 17/12/2026:** laúd anclado al tórax sobre la espalda, con montajes musicales conservados. Misiones al 75 %, experiencia compacta, vida con cara circular estática y lista única de acompañantes sin tarjetas de bonus. Doce pasos originales más tenues; volumen de pasos -14 dB y timbre provisional editable. **221 controles aprobados y seis capturas revisadas** en copia aislada antes de incorporar el conjunto al juego principal. [Galería, parámetros y límites](HUD_LAUD_PASOS_20261217.md). Guardado habitual intacto; reiniciar y Continuar. Sin recursos externos, créditos ni publicación remota.

**Cruces y cubiertas corregidos · 17/12/2026:** seguimiento compartido de Bardo, Nehemías y Whiskerwolf con evasión, separación durante la marcha y formación adaptada al espacio. Respaldo continuo de los tres módulos de techo de Albor, sin tapar recortes exteriores; encuentro rebajado en cumbrera y paja existente. **141 controles aprobados**, revisión gráfica autorizada, 12 capturas y 125 fotogramas; sin cruces en 2.188 pasos físicos observados. Preparado en copia aislada antes de incorporar la revisión completa al juego principal; base estable anterior `5f19ecd`. [Galería, cambios, pruebas y límites](CRUCES_Y_CUBIERTAS_20261217.md). Caminar/nadar, misiones y partida habitual conservados. Reiniciar y Continuar. Sin créditos ni publicación remota.

**Antecedente aislado (superado por la revisión superior) · 17/12/2026:** aventura real capturada con permiso gráfico, Vulkan/Forward+, perfil independiente y ventana fuera del escritorio. Revisados Albor y marcha/reposo de Bardo, Nehemías y Whiskerwolf. En esta copia: respaldo de paja más próximo/texturado, separación estable al detenerse, laúd más cercano y globo de Nehemías retirado cuando no tiene asunto pendiente. En ese momento no se había incorporado a la carpeta jugable (`5f19ecd`). En esa pasada quedaban juntas del techo y cruces durante la marcha; corregidos y revisados después, en la entrada superior. [Capturas, secuencia, informe y límites](REVISION_VISUAL_ALBOR_COMPANIA_20261217.md). Sin editor/debugger online, guardado habitual ni créditos.

**Cacerías, compañía y Albor · 17/12/2026:** cacerías del Maestro anunciadas en el tablón; Rastreo con respuesta del compañero y marca de tres turnos. Seguimiento del Whiskerwolf estabilizado; cadencia de los tres Escariones ajustada. Nehemías acompaña siete tareas de obra/rescate/pruebas, con recados y vínculo conservados; Bardo visible tras reclutarlo en pueblos y Praderas. Terreno local de Albor adaptado a las estructuras, rampas y preview, con geometría preparada. Trabajo aislado de la versión jugable y comprobador de arranque que inspecciona errores y marcadores finales; reglas en AGENTS.md. [Guía, selección de misiones y límites](AJUSTES_CACERIAS_COMPANIA_ALBOR_20261217.md). Sin debugger ni cambios a la partida habitual; reiniciar y Continuar. Sin créditos ni publicación remota.

**Bardo, Profeta y Krabchio · 17/12/2026:** modelos recibidos incorporados a las escenas existentes; laúd **remesh** separado de 75 cm y 16.000 triángulos. Bardo con piel facial corregida, dedos/contactos ajustados y tres interpretaciones musicales; Profeta usa los clips recibidos y derrota provisional en el combate actual. Tres Krabchio con seis patas independientes, paso/cadencia calibrados, especial +30 % y anómalo con materiales propios. Rig, geometría y piel del normal conservados. Importación con canales constantes retenidos evita arrastrar poses entre clips. **352 controles finales aprobados sin ventanas**, perfil aislado; sin errores de script, aviso conocido de certificados. [Guía, fuentes, galería y límites](BARDO_PROFETA_KRABCHIO_MESHY_20261217.md). Reiniciar y Continuar, sin Nueva partida. Sin créditos Meshy ni publicación remota.

**Albor · cuatro módulos Meshy integrados · 17/12/2026:** fachada cívica con acceso abierto, cinco fachadas de viviendas sustituidas, cobertizo con red reparada y seis taludes en el ramal. Escenas reutilizables y PBR 2K; encaje con colisiones y solares actuales, preview sincronizada e interior cívico conservado sin superponer pavimentos. Lote aprobado T3 Preview + Meshy 7 PBR 2K + tamaño: **84 créditos**, saldo comprobado **270 → 186**; sin regeneraciones pagadas. [Guía, modelos y verificación](ALBOR_MESHY_20261217.md). 102 controles finales aprobados sin ventanas, perfil aislado, sin errores de script; aviso conocido de certificados. Sin revisión gráfica de la aventura en esta sesión. Reiniciar y Continuar, sin Nueva partida. Sin publicación remota.

**Profeta, perfiles retraídos y orden de trabajo · 17/12/2026:** [dos perfiles V3](arte_diseno/personajes/falso_profeta_profundidad_20261217/perfiles_v3/LEEME.md) muestran una cabeza negra con volumen dentro de la capucha y un ojo rojo frontal; retraída tras la corrección del creador para que no sobresalga. ZIP nuevo con frente/espalda conservados y ambos perfiles V3, PNG/CRC/ZIP verificados; V2 solo antecedente. Sin cambios al juego/debugger ni créditos Meshy. **Albor: cuatro módulos ya autorizados** por el creador con el lote propuesto T3 Preview + Meshy 7 PBR 2K + tamaño (84 créditos); estado histórico previo a la reanudación: después se generaron e integraron; ver el estado actual al inicio. No confundir con pendiente de aprobar nuevamente el lote. Saldo consultado: 305; revalidar antes de gastar. Retomar ese lote tras la revisión intercalada, sin generar el Profeta por cuenta del creador.

**Mapa actual y detalle del Profeta · 17/12/2026:** [mapa de la distribución implementada en Albor](arte_diseno/albor/mapa_actual_20261217/albor_distribucion_actual.png), SVG/datos derivados de posiciones actuales y escala física; costa y decoración esquemáticas. [Vista inferior auxiliar del Falso Profeta](arte_diseno/personajes/falso_profeta_profundidad_20261217/05_detalle_desde_abajo_cabeza_v1.png) con volumen negro de cabeza, mentón/cuello y ojos rojos en su superficie frontal; vestimenta aprobada conservada. Detalle complementario para orientar a Meshy, sin sustituir vistas completas ni prometer resultado automático. PNG/CRC/dimensiones/huellas comprobados; sin cambios jugables, Godot/debugger, pruebas pesadas o créditos Meshy. Las cuatro láminas de arquitectura continúan pendientes de aprobación antes de generar 3D.

**Albor redistribuido y láminas para revisión · 16/12/2026:** aplicada la composición aprobada con biblioteca existente: plaza despejada, tablón y oficios, taberna suroeste, ayuntamiento noroeste con rampa, cinco viviendas repartidas, muelle al este y ramal independiente a Praderas/Riscabruna señalizado. Se conservan misiones, interiores, veto con jefe y aldeanos; huida adaptada. Suelo, minimapa y preview comparten la distribución; vegetación fuera de solares/calles. Migración geográfica 9 a entrada segura, sin Nueva partida. Tres terrenos preparados renovados y comprobados, relieve/dimensiones conservados. **125 controles sin ventanas aprobados**, perfil aislado; sin errores de script finales, aviso conocido de certificados. [Guía, archivos y límites](REDISTRIBUCION_ALBOR_20261216.md). [Cuatro láminas originales para revisar](arte_diseno/albor/modulos_20261216/galeria.html), generadas con herramienta integrada de imágenes; no se generaron modelos Meshy ni se gastaron créditos. T3 + Meshy 7 PBR 2K, lote previo 84 créditos estimados: cotizar y aprobar diseños antes de generar. Fachadas jugables aún son las existentes. Sin debugger, partida habitual ni publicación remota.

**Maestro y leyendas:** ya incorporados en Junco; ver [estado narrativo y compatibilidad](MAESTRO_ANOMALOS_Y_VETO_20261216.md).

**Krabchio aprobado + Domador/cacerías/guardado · 16/12/2026:** [ocho vistas individuales 1536 × 1024](arte_diseno/fauna/krabchio_variantes_20261216/vistas_meshy/LEEME.md), dos ZIP para Meshy; frentes de seis patas/dos pinzas y pinzas neutrales revisados. El creador generará los modelos. Especiales únicos de las cuatro cacerías +30 % lineal, colisiones/interacción/copia de arena/cadencia acompañadas. Rastreo certero al 50 %, dos turnos, bloqueado mientras sigue la marca, sin CD adicional ni Acoso. Tras la cacería Uscita (confirmado), básico acertado + Acoso renueva dos turnos; órdenes conservadas. Látigo fijo +4→+3; asaltante N1→N2, PV16→18 y fijo0→1; Capitán PV22→24. Autoguardado 120 s, seguridad manual/cierre/suspensión inmediata. [Guía y límites](AJUSTES_DOMADOR_CACERIAS_20261216.md): 178 controles sin ventanas, 24 duelos breves, mediana 3 turnos mismo nivel/2 inferior, un caso 6. No revisión visual nueva; perfil habitual intacto y sin debugger. Persiste el aviso de certificados; sin avisos de recursos al cerrar estas pruebas. Reiniciar sin Nueva partida; sin Meshy/créditos ni publicación remota.

**Bardo/Profeta y Krabchio · referencias · 16/12/2026:** ocho vistas individuales 1024 × 1536 desde diseños aprobados: frente/izquierda/espalda/derecha, pose A neutra y cabeza alineada. Laúd separado en noveno PNG; dos ZIP de cuatro vistas en Codex/Entregas. [Galería, instrucciones y prompts](arte_diseno/personajes/bardo_profeta_meshy_20261216/LEEME.md). Reversos y detalles ocultos reconstruidos como propuesta, pueden variar entre ilustraciones. [Krabchio: lámina comparativa v1](arte_diseno/fauna/krabchio_variantes_20261216/LEEME.md): especial veterano con pinza dominante/cristal roto; anómalo violeta/ámbar. Pendiente aprobación antes de vistas Meshy; seis patas y dos pinzas a comprobar al prepararlas. Diez PNG y dos ZIP verificados, sin 3D, créditos, motor/debugger o cambios jugables.

**Serrabeak · patas y alas corregidas · 16/12/2026:** codos delanteros con plano estable y límites de flexión; recuperación del paso suave y cadencia acorde al apoyo. Alas abiertas desde hombro/codo, abanicos en lados separados. Cambian los cinco clips, malla y rig de reposo idénticos: sustituye la conservación de marcha/carrera/derrota de antecedentes inferiores. 17 + 23 + 170 = 210 controles aprobados; [video de 23,27 s y seis capturas](arte_fuente/serrabeak_patas_alas_20261216/galeria.html), revisión de frente/perfil/espalda. [Guía, fuente, ajustes y límites](SERRABEAK_PATAS_Y_ALAS_20261216.md). Grabación con permiso vigente y perfiles aislados; procesos cerrados. Reiniciar sin Nueva partida. Pendiente valoración artística del creador; sin créditos ni publicación remota.

**Serrabeak · revisión de lectura y MP4 · 16/12/2026:** el creador veía poses casi iguales; se ampliaron miradas, alas y ataque. Preparación baja pico ~43 cm. La prueba integra el apoyo dinámico del adaptador (hasta 2,1 cm de compensación); no confundir la altura del clip aislado interpolado con su reproducción sobre terreno. 23 controles específicos + 170 de regresión aprobados. [Video de 21,6 s, cuatro capturas y fuente](arte_fuente/serrabeak_movimiento_20261216/galeria.html). [Guía vigente](SERRABEAK_REFERENCIA_20261216.md). Caminar/correr/derrota y malla idénticos, reglas y guardado conservados. Repetición lenta solo en demostración; MovieWriter a tiempo fijo no mide FPS. Permiso gráfico/pesado vigente, perfiles aislados y procesos cerrados.

**Serrabeak · referencia de movimiento · 16/12/2026:** video aportado aplicado a Reposo/Ataque; ocho segundos de reposo, cuello/pecho coordinados y alas con retraso entre articulaciones. Valores en herramientas/blender/serrabeak_referencia.json; fuente y rig conservados. Corregida mezcla congelada de acciones: avanzar AnimationPlayer antes de seek; mezcla_accion exportada y caída aplica pose final al completar espera. 20 controles específicos + 170 de regresión y 16 capturas, perfiles aislados y permiso gráfico/pesado vigente. [Guía y evidencia](SERRABEAK_REFERENCIA_20261216.md). Caminar/correr/derrota y atributos de malla idénticos, reglas/guardado conservados. Arte provisional, reiniciar sin Nueva partida; sin créditos ni publicación remota.

**Fauna Meshy · lote integrado · 16/12/2026:** ocho GLB recibidos, cinco clips esqueléticos funcionales por copia, seis huesos añadidos a Serrabeak y seis a Krabchio. Conectados a escenas habituales/arena/cacerías; Anómalos propios de Uscita/Escarión sin tintado genérico. 335 controles aprobados, 40 capturas y aventura breve ~33 FPS en RX 580, con autorización y perfiles aislados. [Guía y evidencia](LOTE_FAUNA_MESHY_20261216.md). Ignorar accesorios rígidos sin piel en apoyo: corrige error al duplicar especiales en arena. Fuentes intactas, materiales hasta 2K, animaciones reemplazables; diseños especiales/Anómalos de Krabchio/Desgarracarnes pendientes. Certificados y 75 objetos al cerrar dos cargas siguen pendientes. Sin cambiar reglas/guardado ni gastar créditos. Reiniciar sin Nueva partida.

**Escarión · vistas para Meshy · 16/12/2026:** ambos diseños v2 aprobados; ocho PNG individuales 1254 × 1254 en pose neutra, frente/izquierda/espalda/derecha. [Galería, instrucciones, prompts y procedencia](arte_diseno/fauna/escarion_variantes_20261216/vistas_meshy/LEEME.md). Especial con ojo blanco y cicatrices a la izquierda, ojo sano/pata sin cicatrices a la derecha; Anómalo rojo/granate con bordes marfil. Perfiles corregidos a vista lateral con patas superpuestas en reposo. Dos ZIP separados en Codex/Entregas, PNG y paquetes verificados. Detalles antes ocultos reconstruidos como referencia ilustrada. Sin 3D, Meshy/créditos, motor/debugger ni cambios al juego/guardado; el creador generará los modelos.

**Escarión · revisión visual v2 · 16/12/2026:** especial avejentado con placas gastadas, cicatriz en pata delantera izquierda y sobre el ojo izquierdo blanco/opaco; Anómalo rojo/granate con bordes marfil y cresta irregular, según correcciones del creador. [Lámina vigente, prompt y procedencia](arte_diseno/fauna/escarion_variantes_20261216/LEEME.md). Ambas variantes pendientes de revisión antes de las vistas Meshy. Ceguera solo visual, sin reglas nuevas; sin 3D, créditos, motor/debugger ni cambios jugables.

**Escarión · lámina comparativa v1 · 16/12/2026:** propuestas de especial y Anómalo basadas en el diseño aprobado de superficie. Especial con placas reforzadas, arista quebrada y marcas de combate; Anómalo azul pizarra con bordes marfil y cresta irregular. [Lámina, prompt y procedencia](arte_diseno/fauna/escarion_variantes_20261216/LEEME.md). Ambas pendientes de revisión del creador antes de preparar vistas Meshy. Sin 3D, motor/debugger, créditos ni cambios jugables.

**Uscita · vistas para Meshy · 16/12/2026:** aprobados especial v2 y Anómalo; ocho PNG individuales 1254 × 1254 en pose neutra, frente/izquierda/espalda/derecha por variante. [Galería, instrucciones y procedencia](arte_diseno/fauna/uscita_variantes_20261216/vistas_meshy/LEEME.md). Especial con cuerno cortado y cicatrices en el lado izquierdo; Anómalo con asimetría y paleta preservadas, perfil derecho corregido. Dos ZIP en Codex/Entregas, ocho PNG y paquetes verificados. Partes antes ocultas reconstruidas como referencia ilustrada. Sin 3D, Meshy/créditos, motor/debugger ni cambios jugables o de guardado; el creador generará los modelos.

**Uscita · revisión v2 · 16/12/2026:** creador aprueba el Anómalo de v1 y pide reforzar el especial. [Lámina v2 y estado](arte_diseno/fauna/uscita_variantes_20261216/LEEME.md): un cuerno claramente cortado y cicatrices de hombro evidentes; especial pendiente de revisión. Anómalo conservado visualmente, referencia aprobada en v1. Sin vistas Meshy, modelos 3D, cambios jugables, motor/debugger ni créditos.

**Uscita especial y Anómalo · lámina propuesta v1 · 16/12/2026:** dos variantes desde el Uscita aprobado: especial ocre de cuernos robustos/gastados y cicatriz; Anómalo marfil con marcas azul grisáceas y cuernos desiguales. [Lámina, referencias y prompt](arte_diseno/fauna/uscita_variantes_20261216/LEEME.md). Pendiente de revisión del creador; no preparar las vistas para Meshy ni generar 3D antes de revisar. Sin cambios al juego/modelos/guardado, sin motor/debugger ni créditos Meshy.

**Carga inicial, población e hitos del Domador · 16/12/2026:** geometría exacta preparada para Salbruma/Junco/Albor y calzadas/37 colisiones de Riscabruna; construcción sin ventanas 25,50 → 10,82 s (−57,59 % en la muestra). Menú con recursos en segundo plano y avance, sin cambiar confirmación ni guardado. Quedan 10 Uscita, 11 Escariones y 7 Krabchio, más separados; reaparición individual de 180 s conservada. Cacerías del Domador por las cuatro entregas acordadas, sin avistamiento/encadenamiento y con niveles de uso/recibos anteriores conservados; Cazador intacto. 115 controles aprobados sin ventanas ni duelos, perfil temporal, sin importaciones o créditos. [Guía, evidencia, límites y propuestas visuales pendientes](CARGA_INICIAL_Y_HITOS_DOMADOR_20261216.md). Reiniciar sin Nueva partida; la revisión gráfica de esta distribución queda pendiente. Aviso de certificados y 75 objetos pendientes al cerrar la prueba de dos entradas del Domador: origen por revisar; no declarar resuelta la liberación de memoria. Commit local, sin publicación remota.

**Revisión visual y rendimiento · 16/12/2026:** comprobados manos libres, Uscita y Escarión en movimiento con permiso expreso. Corregidos reposo/galope del Uscita; apoyo reducido y compartido, ritmo visual por distancia con fases distribuidas. Mismos modelos/materiales: llegada pasó de ~5 a ~32 FPS y marcha final ~31 FPS en la prueba breve. 37 controles de fauna, 24 de locomoción y contraste de apoyo/caché/ritmo aprobados. [Video, métricas, parámetros y límites](REVISION_VISUAL_Y_RENDIMIENTO_20261216.md). Carga inicial del mundo todavía pendiente (~23 s medidos); no declarar 60 FPS generales. Perfil habitual intacto, procesos cerrados, sin Meshy/créditos/importación global. Reiniciar sin nueva partida.

**Fauna Meshy y manos libres · 16/12/2026:** Uscita y Escarión descargados integrados en exploración, arena y cacerías. Uscita conserva siete clips; Escarión anima su rig con la marcha articulada y gestos provisionales existentes. Dedos suavemente curvados al correr, armas ocultas; muñecas y reglas conservadas. 61 controles nuevos/actualizados y 37 de regresión aprobados sin ventanas, en perfil aislado. Importación puntual de dos modelos con PBR hasta 2K; fuentes intactas, sin créditos Meshy. [Guía, procedencia, ajustes y límites](FAUNA_MESHY_20261216.md). Sin revisión gráfica ni debugger; reiniciar sin nueva partida.

**Locomoción · revisión visual autorizada completada · 15/12/2026:** jugador real con armadura y manos libres, reposo/marcha/carrera/freno/giros vistos desde frente, perfil y espalda. No se observó retorno a T ni giros bruscos de muñeca en las secuencias revisadas. Video de 22,97 s y diez capturas; prueba y conversión cerradas, perfil habitual intacto. [Resultado, video y límites](LOCOMOCION_SIN_ARMAS_20261215.md). Manos abiertas de Running y futuros clips de descanso quedan para refinado. Sin cambios jugables adicionales; el pendiente de permiso visual del antecedente inferior queda resuelto sólo para esta revisión.

**Locomoción sin armas · 15/12/2026:** estabilizados los cambios reposo/marcha/carrera, fase compartida del paso y mezclas en segundos reales. La figura recibe velocidad real y queda en reposo contra una pared. 56 controles breves sin ventanas aprobados; clips/modelo, combate y guardado conservados. [Parámetros, evidencia y límites](LOCOMOCION_SIN_ARMAS_20261215.md). **Pendiente revisión visual en movimiento con autorización expresa**; no presentarla como realizada. Reiniciar sin nueva partida.

**Manos libres y fauna para Meshy · 15/12/2026:** armas ocultas en exploración y retrato de equipo, sin forzar sus agarres sobre brazos/muñecas; configuración y arena de combate conservadas. 37 controles sin ventanas aprobados. [Referencia anatómica y alcance](REFERENCIAS_DE_MOVIMIENTO_Y_ARMAS_GUARDADAS.md). [Fauna: cuatro vistas individuales por especie](arte_diseno/fauna/vistas_meshy_20261215/LEEME.md), con Serrabeak de alas recogidas hacia atrás por corrección del creador; sin producir 3D ni gastar créditos Meshy. **Provisional:** ocultación en lugar de fundas físicas; reposo generado y detalles no visibles reconstruidos en las referencias. Agarres de combate pendientes de revisión artística, no declararlos resueltos.

**Revisión visual de Domador y Whiskerwolf · 15/12/2026:** salida circular continua del látigo y recuperación; portado largo adelantado y bajo; compañero con reposo animado, apoyo dinámico y seguimiento gradual. Caminar/nado fuente conservados. 329 controles aprobados y revisión gráfica expresamente autorizada, en perfil aislado; video de 38,8 s incluido. [Cambios, parámetros y límites](REVISION_DOMADOR_WHISKERWOLF_20261215.md). Sustituye la elevación fija de 9 cm y el reposo congelado de la integración inicial. Reiniciar sin nueva partida; sin cambios de reglas, modelos o créditos.

**Brazos bajos y látigo · 15/12/2026:** corregido el reposo T y la vuelta a objetivos altos al detenerse. Brazos bajos desde la primera pose y al caminar con las diez combinaciones; agarres, dedos, guardias y cortes conservados. Correa con caída e inercia en espacio mundial, longitud constante y despliegue/retorno, manteniendo mango Meshy. 285 controles sin ventanas aprobados; aviso de certificados, sin errores de script/materiales/UID observados. [Causas, parámetros y límites](REPOSO_Y_LATIGO_20261215.md). Reiniciar el juego, sin nueva partida. Sin modificar modelos, reglas o Whiskerwolf; sin importaciones, créditos ni debugger.

**Whiskerwolf · integrado al Domador · 15/12/2026:** compañero físico en exploración y arena habitual, caminar/nado originales y carrera/ataques corregidos. Vínculo y órdenes siguen dependiendo de sus cacerías, sin otra Salud ni turnos. Seguimiento, agua, transiciones, HUD/Tab y continuidad de partidas conectados; otras clases conservadas. GLB idéntico a la entrega revisada, importación puntual a 240 sin ventanas ni partida habitual. 38 controles aprobados; aviso de certificados de Windows, sin errores de script/materiales/UID observados. [Integración, parámetros y límites](WHISKERWOLF_ANIMACIONES_20261215.md). Evoluciones 3D N4/N7/N10 pendientes de modelos; procesos cerrados, sin créditos ni publicación remota.

**Whiskerwolf · revisión visual completada · 15/12/2026:** comparación animada autorizada en Godot aislado: carrera y tres ataques sin cruces observados del plano; caminar y nado originales conservados, incluido el cuerpo sumergido. Detectado y resuelto en el visor el remuestreo del importador: usar `animation/fps=240`, pues 30 descarta correcciones. Seis acciones verificadas en el motor; video comparativo y guía incluidos en la entrega. Archivos del modelo intactos, sin cambios a la aventura/guardado ni créditos. [Resultado, importación y límites](WHISKERWOLF_ANIMACIONES_20261215.md). Visor cerrado; la autorización gráfica fue para esta revisión.

Validación final: **399 controles aprobados** (70 de catálogo/acciones completas, 106 de protagonista/arena/inventario, 141 de presentación de clases, 61 de dedos y 21 de recorrido del hacha). Sin errores de script/materiales/UID observados en esos registros; queda el aviso del almacén de certificados de Windows. Importaciones limitadas a las once piezas en un proyecto aislado.

**Armas Meshy y recorridos · 15/12/2026:** generado e integrado el lote aprobado de once piezas T3 + Meshy 7 PBR 2K: 231 créditos exactos, saldo 1091 → 860. Catálogo compartido por exploración, combate e inventario; escudo/daga reutilizados, cuerda/flecha/correa conservadas. Montaje en metros y materiales adaptados. Separación visual de cuerpo/apoyo, recuperación del mandoble y orden de procesamiento corregidos; dedos/agarres/reglas preservados. [Guía, ajustes, procedencia y límites](objetos/modelos/armas/LEEME.md). Perfil temporal y revisión gráfica autorizada; no se abrió la partida habitual ni se publicó en GitHub. Esta autorización de producción sustituye la pausa histórica del lote.

**Hacha · recorrido corregido · 15/12/2026:** resuelto el pendiente del remate bajo suelo. Sólo durante corte/recuperación del hacha Meshy: límites de mallas reales, rumbo estable cerca de vertical, proyección común de agarres y vuelta desde pose visible. Dedos/centro/eje de palma conservados; sin cambiar impacto único, duración/fracción de contacto, daño, GLB o mandoble. Perfil con margen 6 cm y controles editables; referencia en plano de apoyo a la altura de los pies, no colisión universal con decorado. 329 controles aprobados, gráfica autorizada y perfiles aislados; aviso de certificados, sin errores de script observados. [Rector](MODELO_MESHY_KLAIMYR.md). Capturas en Codex/Revisiones/Hacha_Recorrido_20261215, ejecuciones terminadas. Sin Meshy/importaciones/publicación remota.

**Dedos cerrados · 15/12/2026:** por pedido explícito, `guardian.glb` incorpora formas reversibles Agarrederecho/izquierdo (nombres exactos `AgarreDerecho`/`AgarreIzquierdo`), no nuevos huesos de falange. Eje Z de palma sobre mango y centro reflejado por mano; giro sobrante de muñeca hacia antebrazo. Manos libres/nado abiertas, cuerda del arco cierra durante tiro; copias independientes. Cortes guardan dirección del clip fuente antes del ajuste de ambas palmas, sin cambiar tiempos o daño. Fuente intacta/copia/manifest en Codex/Revisiones/DedosMeshy_20261215, script y ajustes versionados. Importación puntual aislada, no global; texturas/UID conservados. Banco gráfico autorizado cerrado y 106+141+61 controles aprobados, aviso de certificados sin errores de script observados. [Rector](MODELO_MESHY_KLAIMYR.md). Reiniciar juego; no afirmar rig por dedo ni encaje perfecto con futuros mangos.

**Bárbaro · corrección de reposo tras captura · 15/12/2026:** la pose neutral heredaba clavículas de T y los agarres PESADA eran altos. Ahora el neutral relaja clavículas 10°; el Bárbaro Meshy usa manos a cintura, codos bajos y segunda palma opuesta dentro del mango (18 cm mandoble/26 cm hacha). Marcha pesada con elevación propia de 2 cm/apoyo 18 cm; el polo bajo no se impone en aire/nado. No se cambian huesos de enlace, GLB, cortes fuente ni reglas. Gráfica autorizada revisada frente/lado/espalda y marcha, perfil aislado; 106 + 141 controles aprobados, aviso de certificados sin errores de script observados. [Rector](MODELO_MESHY_KLAIMYR.md). Dedos sin cierre completo pendientes. Procesos cerrados; mantener consulta previa fuera de este chequeo.

**Revisión gráfica puntual autorizada · 15/12/2026:** el creador permitió usar debugger para este chequeo. Banco aislado con ventana/capturas del motor; control de ventanas no pudo inicializarse, no afirmar uso del panel Debugger del editor. Poses procedurales ajustan el conjunto de agarres al alcance del cuerpo (margen editable 1,08); conservan contacto y evitan extensión observada de 1,482. Escudo/arco verticales, maza/hojas bajas y asta hacia fuera. 106 + 127 controles finales aprobados; aviso de certificados documentado, sin errores de script observados. [Rector](AUDITORIA_PROTAGONISTA_20261215.md). Sin modelos nuevos ni cambios mecánicos; dedos/clips/pies en desniveles pendientes. Procesos cerrados/perfil habitual intacto. Consultar antes de futuras ventanas; esta autorización no elimina la regla general.

**Auditoría del protagonista y clases · 15/12/2026:** corregidos desajuste entre palma y objeto físico tras correr/reequipar, y ataques del Pícaro/Domador desde fuera de alcance visual. La prueba anterior de proxies no detectaba la separación de la empuñadura: ahora también se mide el objeto. Ocho variantes/diez combinaciones revisadas; 245 controles aprobados sin ventanas/perfil habitual ni errores de script observados; aviso de certificados del anfitrión documentado. Rector [AUDITORIA_PROTAGONISTA_20261215.md](AUDITORIA_PROTAGONISTA_20261215.md): pendientes de dedos, clips y revisión visual de deformaciones. Sin debugger/importación global/pruebas pesadas/Meshy. El creador generará los modelos después; mantener las láminas y esperar entregas, sin iniciar nuevas generaciones durante este frente.

**Compañero · vistas individuales v4 para Meshy · 15/12/2026:** se verificó en ayuda/API oficiales que Multi-View admite cuatro imágenes por carga; el creador eligió frente/izquierda/espalda/derecha. Preparados 16 PNG independientes sin rótulos, cuatro por etapa base/N4/N7/N10, desde las referencias neutrales v3; corregidas coherencia de colmillos y laterales. [Galería e instrucciones](arte_diseno/companero_domador/vistas_meshy_20261215_v4/LEEME.md), prompts/procedencia, ZIP general y uno por etapa en Codex/Entregas. Arte inspeccionado y archivos/dimensiones/hashes/ZIP verificados; no se creó modelo, ni se gastaron créditos Meshy, ni se abrió motor/debugger. V3 conserva el diseño; usar v4 como entradas separadas. No mezclar evoluciones. Las armas siguen aprobadas y pendientes de producción 3D, sin repetir esas aprobaciones.

**Compañero · referencias neutrales v3 · 15/12/2026:** por pedido del creador se eliminan giros de cabeza y apoyos en paso: base/N4/N7/N10, una lámina por etapa, con ambos perfiles, frente y espalda. Cabeza alineada, apoyos parejos y cola corta relajada; identidad/evoluciones preservadas visualmente. [Índice y prompts](arte_diseno/companero_domador/neutro_20261215/LEEME.md), cuatro PNG 1536 × 1024 verificados y ZIP v3 en Codex/Entregas. V2 con tres cuartos pasa a antecedente. Sin 3D, motor/debugger/importaciones/pruebas pesadas o créditos Meshy. Valoración del creador pendiente. Además quedan **aprobados los once diseños de armas**, con presupuesto T3 + Meshy 7 PBR 2K de 231 créditos ya autorizado; producción 3D aún sin iniciar mientras se atiende este pedido de referencias. No volver a pedir esas aprobaciones salvo cambios de alcance/costo.

**Once armas · láminas para revisar · 15/12/2026:** el creador aprobó el kit completo T3 + Meshy 7 PBR 2K por 231 créditos y pidió ver los diseños antes del 3D. Once PNG individuales 1024 × 1536, numerados y agrupados por clase, con prompts/procedencia y [galería local](arte_diseno/armas_clases_20261215/galeria.html). Escudo vigente v2, de una sola pieza; v1 sólo como antecedente. ZIP en Codex/Entregas. Arte inspeccionado y copias/dimensiones/hashes verificados. **Esperar revisión visual antes de generar modelos**; cero créditos Meshy gastados en este paso. Sin motor/editor/debugger, pruebas/importaciones o cambios jugables. Guía [ARMAS_MESHY_PLAN.md](ARMAS_MESHY_PLAN.md).

**Agarre de escudo y marcha con equipo · 15/12/2026:** corregida la orientación de la mano izquierda del rig Meshy al sujetar el escudo y añadido su maneral físico. Marcha con brazos más bajos: armas de una mano/escudo acompañan el clip, armas largas conservan apoyo sobre el mango y portado junto al cuerpo; mezcla y medidas editables. Guardia, estadísticas, originales y partida habitual conservados. 106 controles sin fallos en perfil temporal y sin ventanas/debugger; valoración visual del creador pendiente. Propuesta de once armas únicas y presupuesto consultado en [ARMAS_MESHY_PLAN.md](ARMAS_MESHY_PLAN.md): T2/T2.5 176, T3 231 créditos por el lote con textura 2K/tamaño. No se crearon imágenes/modelos ni se gastaron créditos; generación pendiente de elección/aprobación.

**Equipo Meshy activo · 15/12/2026:** cuatro apariencias T3 + N1 2K generadas con autorización (presupuesto previsto 84 créditos), ajustadas al mismo rig: peto con hombros, arnés abierto, brazales y protección de cola. Catálogo editable por ID; objetos, premios y Defensa conservados. Originales/referencias y ajustes preservados; prendas simples anteriores como respaldo. Corregido alcance visual de manos en estocadas bajas. 60 controles aprobados sin ventanas y en revisión gráfica breve autorizada; perfiles temporales, sin partida habitual ni publicación remota. Detalle y límites en [EQUIPO_MESHY.md](EQUIPO_MESHY.md). Sustituye las apariencias simples descritas en los antecedentes; medidas/diseños provisionales pendientes de valoración del creador.

**Protagonista Meshy integrado · 14/12/2026:** importación y revisión visual autorizadas expresamente en este turno. Nueva escena predeterminada compartida por exploración, arena e inventario; modelo/texturas del creador, 12 clips originales a 60 FPS más reposo neutral provisional, marcha/carrera y cortes nativos diferenciados para hacha/mandoble. Cola con seis huesos añadidos; cuatro prendas originales ajustadas a su superficie. Armas/reglas/cámara/cápsula/guardado conservados; movimientos sin clip específico mantienen presentación provisional. 53 controles aprobados y capturas revisadas, perfiles temporales, sin partida habitual o publicación remota. Detalle/ajustes/pendientes en [MODELO_MESHY_KLAIMYR.md](MODELO_MESHY_KLAIMYR.md). Sustituye el estado de integración pendiente inferior.

**Nuevo protagonista Meshy · 14/12/2026:** el creador confirma usar el modelo del paquete Emberclaw como protagonista. Auditoría estática: 12 clips a 60 FPS, 28 nodos de hueso, una malla y cuatro texturas 4K; sin cadena de cola ni dedos completos. Catálogo y plan en [MODELO_MESHY_KLAIMYR.md](MODELO_MESHY_KLAIMYR.md). Importación puntual/adaptador/reemplazo pendientes; no cambiar solo el recurso porque animador/equipo anteriores dependen de otro rig. Sin motor/debugger/pruebas pesadas.

**Klaimyr · terminación en punta · 14/12/2026:** el creador corrige la aleta: solicita punta simple, sin aleta terminal. Cinco vistas v3 de cola corta en [índice de referencias](arte_diseno/klaimyr_cola_corta_20261214/LEEME.md), con prompts/procedencia y ZIP actualizado en Codex/Entregas. Sustituye la terminación acuática de v1; originales intactos, revisión visual del creador pendiente. Sin integración 3D, motor/debugger/pruebas.

**Klaimyr · colas más cortas · 14/12/2026:** cinco referencias adjuntas editadas por separado, conservando aleta e identidad visual. Copias PNG 1024 × 1536, prompts y procedencia en [índice de referencias](arte_diseno/klaimyr_cola_corta_20261214/LEEME.md); ZIP de cinco PNG en Codex/Entregas. Originales intactos; pendiente valoración del creador. Sin cambios al juego/modelos, motor/debugger o pruebas.

**Referencia vigente: perspectivas v2 de cola corta · 14/12/2026:** nuevo pedido reduce moderadamente cola en cada fase y sus cuatro vistas. Guardados cuatro PNG `_cola_corta_v2.png` (1536 × 1024) y prompts exactos; ZIP v2 de cuatro imágenes en Codex/Entregas. Índice/procedencia/hashes en `arte_diseno/companero_domador/perspectivas_20261214/LEEME.md`. V1 y comparativas intactas/históricas; tomar las perspectivas v2 como proporción de cola más reciente. Cuerpo/rostro/colmillos y demás diseño preservados visualmente. Sin modelo/integración/canon nuevo/motor/debugger/pruebas. Siguiente paso del creador: valoración y 3D externo.

**Cuatro láminas de perspectivas · 14/12/2026:** creador responde «Está mucho mejor» a v2 y solicita perspectivas para pasarlas a 3D; aclara una imagen por nivel. Base/N4/N7/N10 se entregan en PNG separados 1536 × 1024, cuatro vistas por archivo, basados en sus columnas de la evolución aceptada. Índice/prompts/hashes en `arte_diseno/companero_domador/perspectivas_20261214`; ZIP de cuatro imágenes en Codex/Entregas. Son referencias ilustradas: escala entre archivos no determina tamaño entre niveles. Sin fijar bonos/nombre/reglas futuras o integrar modelos. No juego/editor/debugger/pruebas/importaciones. Próximo paso externo del creador: modelado 3D; guía DOMADOR_Y_CACERIAS.md. Sustituye el pendiente de producir perspectivas de los antecedentes inferiores.

**Compañero: base aceptada, evoluciones en revisión · 14/12/2026:** creador pidió N4/N7/N10 y corrigió v1 para solicitar una mutación gradual más marcada hacia tigre dientes de sable. V2 vigente: colmillos crecen por etapa, cara/orejas y cuerpo pasan a gran felino, rayado y antebrazos/pecho se refuerzan; identidad/paleta inicial conservadas. `arte_diseno/companero_domador/evoluciones_20261214` guarda v1 histórica y v2, prompts, hashes y alcance. No confundir dirección base aceptada con aprobación de evoluciones/medidas/mecánicas: no se implementan bonos/N7/N10/nivel animal/3D. Original base intacto y arte fuera de importación; sin editor/debugger/pruebas. Próximo paso: revisar v2 con el creador; DOMADOR_Y_CACERIAS.md.

**Compañero del Domador · propuesta A · 14/12/2026:** pedido de lámina previa al 3D atendido con «Rastreador de ribera», descriptor provisional de cuadrúpedo felino costero pizarra/arena, rostro angular, patas anchas y cola fuerte. Referencias aprobadas inspeccionadas; lámina principal/rostro/frente/perfil/espalda generada y preservada íntegra con prompt/procedencia/hash en `arte_diseno/companero_domador/propuesta_a_20261214`, bajo `.gdignore`. Pendiente aprobación/refinado de especie, proporciones, nombre y detalles; no modelar por inferencia. Sin cambios de reglas, silueta del HUD, escena o canon; no editor/debugger/pruebas. Guía DOMADOR_Y_CACERIAS.md.

**Presencia del título · 14/12/2026:** último ajuste solicitado: opacidad del texto 0,28→0,38, trazo reforzado 0,15 con FontVariation y medición por fuente efectiva. Color/encuadre/máscara de roca intactos; sin aclarar fondo o tocar luz/audio. 82 controles y encaje/ocultación en tres formatos sin errores/advertencias finales, sin ventanas/debugger/render/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; apreciación visual pendiente. Después se abordará acompañante del Domador con formato de imágenes aprobadas: especie/diseño siguen abiertos, no implementados.

**Título ambiental detrás de las rocas · 14/12/2026:** pedido aplicado con titulo_de_cueva.gd y titulo_tras_rocas.gdshader: «Proyecto Emblema» grande/tenue, misma máscara del macizo y coordenadas de ilustración. Nuevo include compartido mantiene idéntica refracción de fondo/oclusión, reloj pausado existente. Ajustes de fuente/posición/tamaño/límites/opacidad en ajustes_cueva; texto se adapta para caber en 4:3 y panorámico sin capturar ratón/foco. Opciones sin encabezado duplicado; ilustración/cadencia/audio/aventura conservados. 82 controles + medidas de 3 formatos/oclusión/liberación sin fallos/errores/advertencias finales, perfil temporal/audio Dummy; sin ventanas/debugger/render/importación/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; render/valoración visual pendientes. Sustituye el título aún pendiente de los antecedentes inferiores.

**Fuente del HUD y combate · 14/12/2026:** nuevo pedido aplicado: título oculto en opciones, futura composición detrás de cueva pendiente. Tipografia_hud.tres (20/18 y refuerzo 0,25) compartida por HUD y piel de combate; PV propios 22/rival 18. Habilidades de ancho 180/multilínea, franja y resumen adaptados al alto del grupo; inspección rival separada del texto. EXP envuelve y desplaza el cartel de lugar; vida anclada abajo. HUD incluye avisos, encargos, acompañantes, brújula/sigilo/nombres; mapa grande/diálogos/comercio/tablón intactos. Sin cambios a reglas/guardado/fondo. 82+6 controles y medidas de ocho variantes sin fallos/errores/advertencias finales, sin ventanas/debugger/escenario/modelos/pruebas pesadas. Guía TIPOGRAFIA_DE_INTERFAZ.md; revisión visual pendiente. Sustituye exclusión tipográfica anterior del HUD/combate.

**Inicio sin recuadros; pausa/inventario/diario con Cormorant · 14/12/2026:** nuevo pedido amplía el alcance anterior. Opciones iniciales sin panel/división/fondos de botón, estados legibles por color; título 34/opciones 22, borde inferior del título en Y 50 % (ajustable). Selector/confirmación se centran para caber. Pausa/diario e inventario con configuración separada tipografia_partida.tres, fondos conservados; listas/pestañas/texto enriquecido y mínimo 20 para textos pequeños del inventario, incluido contenido regenerado. Inventario desplazable cuando excede pantalla. Tema global, HUD, combate, comercio, tablón y fondo de cueva intactos. 82 controles y mediciones de 4 páginas/7 pestañas sin errores/advertencias finales, perfil temporal/audio Dummy; sin ventanas/debugger/aventura/pruebas pesadas. Detalle MENU_CUEVA_LA_VOZ.md; revisión estética pendiente. Sustituye restricciones tipográficas del antecedente inferior.

**Menú con fuente de portada · 14/12/2026:** mejora de profundidad valorada positivamente; nuevo pedido acotado a menú inicial/selección. Cormorant Garamond en copia local del tema, incluidas listas, descripciones, confirmación y controles del menú; tamaños editables en `interfaz/menu/tipografia_menu.tres`. Selector dentro de ScrollContainer para ventanas pequeñas, manteniendo título/foco. Tema global, pausa/inventario/diario/HUD y fondo intactos. 82 controles sin fallos/errores/advertencias; mediciones 8 subclases a 1280 × 720 y selector a 640 × 480. Perfil temporal/audio Dummy, sin ventanas/debugger/aventura. Detalle MENU_CUEVA_LA_VOZ.md; revisión estética de fuente pendiente.

**Revelado de roca por profundidad · 14/12/2026:** pedido aprobado implementado: `planos_roca_cueva.svg` RGB de datos con túnel/pared/boca, mezclas suaves y mismas UV. Ambiente relativo 0,32/0,65/1; sustituye halos superpuestos por pesos espaciales y reflejos laterales distintos. Retardos pared/boca 0,45/0,95 s; cola del grupo incluida. Recuperación parcial de detalle v2 solo en reflejos de roca; piso/exterior y oscuridad global conservados. 82 controles breves sin fallos/errores/advertencias, un SVG aislado/perfil temporal/audio Dummy; sin ventanas/debugger/aventura/pruebas pesadas. Render/contraste pendientes de revisión autorizada. Guía MENU_CUEVA_LA_VOZ.md; tiempos y explicación inferiores son antecedentes.

**Exterior con detalle real · 14/12/2026:** el ajuste anterior no bastó porque la imagen v3 casi no conserva detalle fuera de la cueva. Capa exterior nueva con v2 del mismo encuadre; v3 central intacta. Gamma 0,72 y exposición 0,14 propias, máscara natural compartida y ocultación de suelo adicional Y 0,56–0,64. 76 controles breves aprobados sin errores/advertencias, importación aislada del PNG/perfil temporal/audio Dummy; sin ventanas/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md/procedencia. Contraste visual pendiente; el ajuste escalar inferior queda sustituido.

**Exterior tenue · 14/12/2026:** último ajuste pedido: luz_fondo 0,025→0,06 para insinuar algo más los alrededores. Piso oculto, cueva/algas/agua/escala, luz y audio intactos. 74 controles breves sin errores/advertencias, perfil temporal/audio Dummy y sin ventanas/sonido físico/aventura/importaciones. Guía MENU_CUEVA_LA_VOZ.md; contraste pendiente de revisión visual. Residual previo inferior histórico.

**Algas, agua y escala · 14/12/2026:** tres grupos de algas originales transparentes, raíces ancladas y puntas con balanceo; refracción óptica muy leve de varias corrientes lentas, sin superficie/sol. Acercamiento 1,24 (+8,8 % adicional), exterior residual 0,025 pero piso oculto/destellos confinados. Luz lenta/irregular, sonido y portada conservados. 74 controles breves sin errores/advertencias, PNG aislado/perfil temporal/audio Dummy y sin ventanas/sonido físico/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md y procedencia; aspecto real pendiente de valoración. Escala/fondo absoluto inferiores históricos.

**Luz más pausada · 14/12/2026:** último pedido reduce otra vez velocidad: encendidos de 2,8–4,6 s, separación interna 0,7–1,5 s. Brillo/irregularidad/planos/audio/contorno/escala intactos. 67 controles breves sin errores/advertencias, perfil temporal/audio Dummy, sin ventanas/sonido físico/aventura/importaciones. Guía MENU_CUEVA_LA_VOZ.md; percepción visual pendiente. Sustituye tiempos previos.

**Escala de cueva · 14/12/2026:** pedido de cueva algo más grande: acercamiento 1,14 compartido por imagen, contorno, luz y visibilidad de partículas, editable en ajustes. Tamaño lineal +14 % aprox.; arte/luz/tiempos/audio y portada conservados. 67 controles breves sin errores/advertencias, perfil temporal/audio Dummy y sin ventanas/sonido físico/aventura/importaciones/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; revisión visual de escala pendiente.

**Presencia de La Voz · 14/12/2026:** por autorización del creador, menú con núcleo marfil/reflejo frío, tres planos de luz retardados y atenuados hacia la boca, resonancia original de 3,2 s a −34 dB solo en algunos grupos y mínimo 14 s entre apariciones. Silencio/foco y salida liberan/pausan/detienen audio. Identidad reutilizable en efectos/voz, aún no aplicada a visiones/Tableta. Fondo/contorno/piso/portada y aventura conservados. 66 controles sin errores/advertencias con perfil temporal y audio Dummy; un WAV preparado aisladamente, sin ventanas/sonido físico o pruebas pesadas. Guía PRESENCIA_DE_LA_VOZ.md. Revisión audiovisual pendiente; no inferir permiso de ejecuciones gráficas.

**Contorno natural · 14/12/2026:** creador señaló recorte ovalado. Sustituido por arte/mascara_contorno_cueva.svg, trazado de salientes/entrantes con borde suavizado y editable, compartido por imagen/luz/partículas; retirados centro/radio elípticos. Luz, cadencia, fondo negro/piso oculto y portada conservados. 57 controles sin errores/advertencias, importación aislada de un SVG y perfil temporal, sin ventanas/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; revisión visual pendiente. Referencias inferiores al óvalo históricas.

**Aislamiento de cueva · 14/12/2026:** solo cueva/contenido visibles por pedido del creador. Exterior 0,001, región radio 0,32 × 0,29 aplicada también después del destello y a burbujas/sedimento, respetando recorte/piso. Duraciones 1,4–2,6 s y separación 0,4–1 s; aleatoriedad, luz interior, arte y portada conservados. 55 controles ligeros sin errores/advertencias, perfil temporal y sin ventanas/importación/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md. Revisión estética pendiente; cifras anteriores inferiores históricas.

**Luz lenta y fondo casi negro · 13/12/2026:** aplicado pedido de menor velocidad, mayor iluminación y silueta ligeramente más clara sobre exterior más oscuro. Destellos 0,55–1,15 s/separación 0,22–0,65 s, envolvente más suave; azar conservado. Pico 0,60/reflejos 4,6. Ambiente de roca 0,44 frente a exterior 0,06, con región y umbral editables en la textura. Piso oculto/portada/imagen intactos. 54 controles ligeros sin errores/advertencias, perfil temporal y sin ventanas/importaciones/aventura. Guía MENU_CUEVA_LA_VOZ.md; revisión estética pendiente. Sustituye parámetros inferiores.

**Cadencia irregular · 13/12/2026:** quitado doble fogonazo fijo por devolución del creador. Grupos de 1/2/3 con pesos 40/50/10, duración/amplitud/gaps variables y pausa 2–7 s tras cada grupo; máximo dos grupos seguidos de igual cantidad. Azar local separado, semilla_luz=0 aleatoria al abrir y otra semilla reproducible. Parámetros exportados. Oscuridad/luz máxima/imagen/piso/portada conservados. 53 controles breves sin errores/advertencias, perfil temporal, sin ventanas/importación/aventura; apariencia pendiente. Guía MENU_CUEVA_LA_VOZ.md; tiempos fijos inferiores históricos.

**Último ajuste de luz · 13/12/2026:** menos oscuridad solicitada: ambiente 0,36 y viñeta 0,40. Destello muestra más paredes: intensidad 0,48/radio 0,17 × 0,20/reflejos 3,8. Imagen/encuadre, tiempos, fuente oculta y piso negro conservados. 50 controles breves sin fallos/errores/advertencias, sin ventanas/importación/aventura y con perfil temporal. Guía MENU_CUEVA_LA_VOZ.md; revisión visual pendiente. Números anteriores inferiores históricos.

**Cueva abisal v3 · 13/12/2026:** vista distante solicitada resuelta mediante nueva ilustración, no cámara 3D. Siluetas nocturnas y piso oculto; ambiente 0,24/viñeta 0,48 y máscara final de primer plano que evita revelarlo al centellear. Luz difusa aceptada conservada y localizada al nuevo túnel; burbujas a 0,24 de opacidad. PNG original intacto, portada/menú conservados. 50 controles sin fallos/errores/advertencias, importación aislada de un PNG y perfil temporal; sin ventanas/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md y procedencia del arte. Resultado integrado pendiente de valoración visual; no confundir con aprobación de la imagen anterior.

**Luz difusa · 13/12/2026:** aclaración del creador: solo efecto luminoso de relámpago, sin rayo dibujado. Eliminados filamento/ramas y parámetro anterior; ahora fogonazos difusos con fuente oculta y respuesta de la textura de paredes, ajustable. Oscuridad/portada/burbujas/tiempos intactos. 47 controles breves sin fallos o errores/advertencias; perfil temporal, sin ventanas/aventura/importación. Guía MENU_CUEVA_LA_VOZ.md. Esta corrección aún sin revisión visual; rayo literal inferior rechazado.

**Portada y relámpago · 13/12/2026:** cueva más oscura por pedido del creador, luminosidad 0,48/viñeta, relámpago ramificado con dos fogonazos locales y pausa oscura; imagen intacta y burbujas conservadas. Solo «Comenzar aventura» sin marco al entrar; al pulsar aparecen opciones/selector anteriores, sin reiniciar partida. Escape retrocede. 67 controles breves sin fallos. Portada observada en revisión gráfica autorizada para este trabajo, 1280 × 720/30 FPS y perfil temporal, registro limpio; ventana confirmada cerrada, sin relanzar. Ciclo completo del rayo no observado en pantalla, solo verificado por reglas; valoración estética pendiente. Guía MENU_CUEVA_LA_VOZ.md. Permiso no permanente para otros trabajos/pruebas pesadas; versiones inferiores históricas.

**Burbujas y foco del menú · 13/12/2026:** a pedido del creador, movimiento más perceptible: 14 burbujas ascendentes con contorno y luz interior que atenúa el brillo pintado al apagarse; primera subida a los 0,4 s, intervalos 6–9 s y duración 4,2 s. Imagen intacta, parámetros editables. 37 controles sin fallos. El creador autorizó revisión gráfica puntual: menú comprobado a 1280 × 720/30 FPS con perfil temporal, sin errores y ventana propia cerrada al terminar. Sin aventura o pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; valoración estética del creador pendiente. Pedir permiso de nuevo para futuras pruebas gráficas/pesadas: esta excepción no es permanente.

**Imagen aprobada del menú · 13/12/2026:** diorama sustituido tras revisión del creador. Segunda imagen aprobada (centrada, profunda, oscura y sin superficie) copiada intacta en interfaz/menu/arte/cueva_profunda_aprobada.png; animación 2D sutil con pulso localizado y sedimento, configurable y pausada sin foco. Resolución original, recorte simétrico, sin cámara/luces/aventura. 53 controles breves sin fallos; un único PNG importado en proyecto mínimo aislado. Sin ventanas/depurador ni pruebas pesadas; resultado animado aún sin revisión visual. Guía MENU_CUEVA_LA_VOZ.md/procedencia del arte. Las descripciones inferiores del diorama quedan como antecedentes; combate no cambia en este pase.

**Pasivos · 13/12/2026:** aprobación posterior al menú: ambos agotan su principal → Aura/Sangrado/Veneno por Iniciativa del causante → primera baja cancela lo pendiente. Integrado al motor/HUD habituales, con instantáneas de PV y espera correcta del retorno automático. Respuestas inmediatas, kits/cifras, guardados y mecánicas de jefes conservados. 515 controles ligeros sin fallos, sin ventanas/aventura/balance masivo. Guía CIERRE_DE_RONDA_Y_PASIVOS.md. Sustituye la consulta pendiente del párrafo siguiente; no autoriza pruebas gráficas o pesadas. Balance histórico no revalidado para la nueva temporización.

**Menú cueva · 13/12/2026:** fondo anterior liso sustituido por diorama original de cueva sumergida, vista frontal exterior y luz interior tenue irregular, por pedido del creador. Menú/selector/navegación conservados; 45 controles ligeros aprobados, sin renderizado o aventura. Guía MENU_CUEVA_LA_VOZ.md. No se hizo revisión visual ni prueba pesada. Pedido de instancias de combate pendiente: definir cierre de ronda/turno, Iniciativa de pasivos y bajas. No implementar las propuestas todavía no contestadas ni asumirlas aprobadas por la elección de fondo; motor sin cambios.

**Cazador · 13/12/2026:** kit aprobado e integrado en aventura/selector (ocho variantes). Arco, Acecho/En la mira y cacerías con Pulso/Perforante/Repliegue/Desgarradora; recursos editables y recibos v4 separados por variante. La lógica de cacería y su gestor físico se reutilizan; no cambian las reglas del Domador. 280 controles breves sin fallos. Se comprobó selección/Diario/HUD y agarres/secuencia con nodos mínimos sin renderizar; **no se cargó aventura ni se hizo revisión gráfica/balance masivo**. Recorrido integrado preparado, pendiente de permiso. Guía CAZADOR_Y_CACERIAS.md; siguiente diseño Mago, no implementar sin definir su núcleo.

**Clases · 13/12/2026:** elecciones Duelista N2–4 aprobadas e integradas con Contrarréplica/Parry; Guerrero N4 documentado con Buey separado, cambio gratuito, tres técnicas por estilo y atributo común. 435 controles ligeros sin fallos; no se cargó aventura ni se midió masivamente el balance nuevo. Guías DUELISTA_JUGABLE.md/GUERRERO_NIVEL_4.md y estado vivo actualizado. Cazador es el siguiente diseño a acordar, no una clase ya definida; mejoras adicionales de insignia siguen abiertas. Pruebas físicas de Domador y recorrido Duelista requieren permiso, que todavía no fue otorgado. No abrir gráficos ni pruebas pesadas por interpretar «sigamos» como aprobación de esas ejecuciones.

**Restricción expresa del creador · 12/12/2026:** el creador trabaja con otros procesos en vivo. Pruebas livianas únicamente `--headless`, con perfiles temporales. Antes de abrir juego/editor/depurador o cualquier instancia gráfica, incluso fuera de pantalla, pedir permiso y esperar aprobación. Pedir permiso también para simulaciones numerosas, importaciones costosas u otras pruebas pesadas que puedan interferir. Ver AGENTS.md; esta regla prevalece sobre las instrucciones gráficas históricas que siguen.

**Órdenes · 12/12/2026:** tres recompensas aprobadas de especiales, catálogo reutilizable, Tambaleo/Ceguera/Sangrado y mejora de rastreo N4 implementados. Veneno reservado para otra especie. 103 comprobaciones ligeras aprobadas; prueba física preparada y pendiente de permiso. Detalle vigente al inicio de [DOMADOR_Y_CACERIAS.md](DOMADOR_Y_CACERIAS.md).

**Clases · 12/12/2026:** incorporado Domador con primera cacería de un Uscita especial y Vínculo; +2 de daño fijo para ambos estilos de Guerrero. Guías [DOMADOR_Y_CACERIAS.md](DOMADOR_Y_CACERIAS.md) y [PLAN_CLASES_RESTANTES.md](PLAN_CLASES_RESTANTES.md). Cazador/Mago necesitan definición; las otras cacerías esperan premios. 442 comprobaciones finales aprobadas; no se declara revisión visual nueva. La tabla del balance anterior queda histórica para Guerrero.

**Actualización Codex · 12/12/2026:** balance provisional de las seis variantes y auditoría de encargos/EXP/conjunto cerrados en [BALANCE_Y_PROGRESION_ACTO_1.md](BALANCE_Y_PROGRESION_ACTO_1.md). Recursos de combate calibrados; no se cambiaron fuentes de premios ni reglas de progresión. La tabla antigua de Serrabeak queda sustituida por el banco con elecciones válidas y pasivas reales. Mantener las pruebas aisladas y sin depurador visible.

**Actualización Codex · 10/12/2026:** cierre jugable de Salbruma integrado y salida de Albor con guardia. Estado vigente y advertencias de balance en [CUMBRE_SERRABEAK_Y_TABLETA.md](CUMBRE_SERRABEAK_Y_TABLETA.md) y [ESTADO_Y_PROXIMOS_PASOS.md](ESTADO_Y_PROXIMOS_PASOS.md). Los datos operativos/anatomía/diseño de noviembre que siguen son antecedentes y ceden ante las decisiones posteriores del creador.

Estado actualizado al 19 de noviembre de 2026. Este documento es para quien continúe el
trabajo, sea persona o IA. Para uso diario del proyecto (controles, carpetas,
cómo agregar un encargo o un árbol) está `LEEME.md`.

## 1. Qué es

Prototipo de un RPG por turnos con exploración en tercera persona, hecho por
dos amigos. El diseño vive en el **Documento Maestro**, fuera de esta carpeta:

    /Users/brianbenitez/Downloads/Proyecto_Emblema_Documento_Maestro.docx

Se lee con `textutil -convert txt -stdout <ruta>`. La versión leída fue la 35
(12 de septiembre de 2026); conviene releerlo antes de trabajo de contenido,
porque puede haber una más nueva.

- Motor: **Godot 4.7.2**, en `/Applications/Godot.app`. Render Forward+, física Jolt.
- Estilo: **"pixel 3D"**: mundo 3D dibujado a unos 270 píxeles de alto y
  ampliado sin suavizado, con luz por bandas y colores decididos por téxel.
- Idioma: todo en español (nodos, scripts, variables, comentarios), sin
  acentos ni ñ en los identificadores.
- Hay repositorio Git: Codex trabaja en `main` y Claude en su carpeta y rama `claude`.

## 2. Reglas del canon (obligatorias)

Las impone el propio Documento Maestro:

1. No completar huecos por inferencia: lo "pendiente" sigue pendiente.
2. No registrar como canon nada que el usuario no haya aceptado.
3. Ante una contradicción, frenar y preguntarle al usuario.
4. Actualizar el Documento Maestro solo si el usuario lo pide expresamente.

En la práctica: todo lo que se cree sin respaldo del documento se nombra y se
presenta como **marcador de posición** o **prueba**, y se anota en la sección
"Qué es provisional" del `LEEME.md`.

**Decisión ya tomada por el usuario:** el documento dice que los Neptunos
conservan siempre la cola, pero el juego transcurre en tierra y con saltos.
Consultado, el usuario eligió "túnica larga, sin decidir". El protagonista
**no debe mostrar piernas ni cola** hasta que el usuario lo resuelva.

## 3. Qué está hecho

| Área | Estado |
| --- | --- |
| Render pixel 3D | Autoload `Pixelado`; F2/F3 cambian el tamaño del píxel. |
| Protagonista | Movimiento relativo a la cámara, carrera con Shift, velocidad que baja al vadear, salto con margen "coyote", doble salto en la isla y retorno desde agua honda. |
| Figura del protagonista | Figura low-poly con túnica cerrada, capa en tres tramos, ojos que parpadean y contorno de un píxel. Animación por fórmulas. |
| Cámara | Orbital con brazo que evita el terreno, zoom, ratón y mando. |
| Primer tramo de Salbruma | Escena principal. Llegada al oeste, Bajíos, Puerto Junco con muelle, Caleta río arriba y Marismas del Caparazón al noroeste. Plano con la posición del jugador en M. |
| Isla de prueba | Terreno generado con ruido, agua con espuma, cielo en bandas, nubes, rocas con recorrido de doble salto. **No es canon.** |
| Vegetación | Árboles por manchones con ventana en la copa. En Salbruma, pasto bajo y alto que ondea y se aparta al paso del protagonista. |
| Interacción | Zonas `Interactuable` + detector en el jugador; aviso "E · acción". |
| Diálogo | Caja con texto letra por letra y opciones. |
| Encargos | Autoload `Encargos`; cada encargo es un `.tres`. |
| Primer encargo | Pescador de Puerto Junco: 7 lomos de Uscita, con el diálogo textual del documento. Jugable de punta a punta. |
| Segundo encargo | Guardia de Puerto Junco: derrotar 7 Asaltantes Klaimyr en la Caleta. Los dos encargos de la primera tanda se juegan en Salbruma y en la isla. |
| Segunda tanda | Disponible al entregar los dos primeros encargos. El jefe pesquero pide levantar tres defensas, y el pescador siete cueros de lagarto armado. |
| Tercera tanda | Emboscada con tres asaltantes, rescate y regreso a pie con el jefe pesquero, y defensa de Junco contra el capitán. El tablón ofrece los dos últimos encargos. |
| Puerto Albor | Viaje por el Sendero de los Faros bajo la misión dorada, primera tanda (gruta, arena del cayo, caparazones de Krabchio) e investigación del profeta (encargos 4 a 7 del 9.7) hasta la visión de La Voz y la misión dorada siguiente. |
| Fauna | Uscita en los Bajíos y lagarto acorazado en las Marismas. Las manadas se reponen al volver al poblado. |
| Combate de prueba | En el lugar, 1 contra 1. El rival anuncia una intención según su patrón. Atacar, defender, preparar y huir. Defender una embestida habilita un golpe certero. |
| Agua | Ondas de pisadas y salpicaduras al vadear o caer. La física de las pasarelas y del agua honda se conserva. |

## 4. Qué falta y qué está esperando al usuario

- Queda por definir el formato definitivo del combate y lo que el documento
  deja pendiente: estadísticas, habilidades y las cinco clases. El encuentro
  en el lugar se implementó para ver y probar el flujo.
- La localización definitiva de la emboscada y los detalles del
  enfrentamiento final siguen pendientes en el Documento Maestro.
- Ampliar el recorte jugable a las 16 SubZonas de Tierras de Salbruma y
  dividirlo en etapas. El primer tramo es un escenario continuo.
- Albor está jugable de punta a punta. Lo siguiente del documento es el
  trayecto a Riscabruna (Praderas de Piedra y Paso de los Vientos), el bardo y
  la ciudad minera. Quedan pendientes la tienda, la forja, la posada y las
  recompensas de Albor (comercio y mejora de equipo), que el documento no define.
- Fauna Anómala, guardado y sonido provisional implementados.
- Los jefes deben tener un tope de 15 turnos cuando se implementen.

## 5. Arquitectura

Autoloads, en este orden (`project.godot`):

- `Pixelado` (`nucleo/pixelado.gd`): fija el escalado 3D con vecino más cercano.
- `Encargos` (`nucleo/encargos.gd`): estados DISPONIBLE → ACTIVO → CUMPLIDO → COMPLETADO.
  Los IDs de `requisitos` deben estar COMPLETADO para ofrecer el encargo.
  El segundo argumento de `contar` admite el ID de un punto único.
- `Guardado` (`nucleo/guardado.gd`): JSON versionado en `user://`, respaldo,
  carga con Continuar y guardado al avanzar en encargos o cerrar el juego
  durante una partida. Cada sistema
  expone `a_diccionario()` / `desde_diccionario()`. Los nodos del grupo
  `persistentes` se identifican por su ruta dentro de cada escena. La carga
  en una escena abierta la reconstruye; el rescate retoma junto al protagonista.
- `Interfaz` (`interfaz/interfaz.tscn`): ayuda, seguimiento, aviso,
  cartel del lugar (`Lugar`), nombres sobre los habitantes (`Rotulos`,
  `interfaz/rotulos_de_personajes.gd`), `Interfaz.dialogo` e `Interfaz.combate`.
  Todo usa `interfaz/tema.tres`: fuente Pixelify Sans y marcos de
  `interfaz/marcos/` (se regeneran con `herramientas/generar_marcos.py`).

Capas de física 3D: 1 mundo · 2 jugador · 3 interactuables · 4 criaturas ·
5 vegetación. La cámara solo choca con la 1, por eso ignora troncos y animales.

Datos globales de shader (declarados en `project.godot`, sección `shader_globals`):

- `terreno_mapa_altura`, `terreno_origen`, `terreno_paso`, `terreno_puntos`:
  los publica `mundo/terreno.gd`; los usan los shaders de suelo y agua.
- `protagonista` (vec4: posición + radio): lo publica la cámara; lo usa el
  follaje para abrir la ventana.
- `rival_de_combate` (vec4 con la posición de los pies y el radio del claro)
  permite que el shader incline el pasto entre ambos combatientes durante el duelo.

Piezas principales:

- `jugador/jugador.gd` mueve; `jugador/figura.gd` dibuja y anima. Se hablan
  con `animar(...)`, `al_saltar()`, `al_doble_salto()` y `al_aterrizar()`.
- `personajes/aldeano.tscn` aporta la figura low-poly del jefe pesquero en
  Junco y en el rescate. `personajes/capitan_klaimyr.tscn` deriva su figura
  del asaltante Klaimyr. La prueba de Meshy quedó en `arte_fuente/personajes/`.
- `mundo/terreno.gd` (`@tool`): malla, colisión y mapa de altura. Emite
  `generado`. `altura_en(x, z)` da la altura sin usar física.
- `interfaz/menu_principal.tscn` abre `mundo/salbruma/salbruma.tscn` al
  continuar o empezar una partida. El trazado fija
  los hitos y senderos. `terreno_salbruma.gd` crea el relieve y la máscara
  de suelo, y `elementos_de_salbruma.gd` añade puentes, casas y muelle.
  `interfaz/mapa_de_salbruma.gd` dibuja el plano a partir de ese relieve.
- `pasto_de_salbruma.gd` agrupa las matas en lotes `MultiMesh` sin colisión.
  `shaders/pasto.gdshader` usa la posición del protagonista para doblar
  las puntas. Las raíces quedan en su lugar.
- `defensa_de_junco.tscn` es el acopio reutilizable. Cada instancia tiene
  una `clave` distinta. Al construir cambia de modelo, queda sólida y deja
  de aparecer en el plano de M. El estado de cada punto se conserva en la partida.
- `encuentro_de_junco.gd` activa los rivales de la emboscada y del ataque
  final solo con su encargo en curso. El capitán usa `limite_de_turnos`.
  `rescate_de_junco.gd` alterna la presencia del jefe y lo guía por las
  huellas del protagonista de vuelta a Junco.
- `mundo/agua_con_pisadas.gd` toma la posición de los pies y la altura real
  del suelo. Publica ocho impactos a `agua.gdshader` y emite las gotas.
- `mundo/arboleda.gd` (`@tool`): planta árboles usando `terreno.altura_en`.
- `nucleo/suelo.gd`: altura del suelo por rayo de física (solo en juego).
- `personajes/dador_de_encargos.gd`: ofrece su lista de encargos en orden.
- `fauna/criatura_de_prueba.gd`: paseo e inicio del combate por interacción
  (Uscita) o por cercanía y nivel (Klaimyr). La victoria avisa a
  `Encargos` antes de retirar a la criatura. `Manada` reparte y repone al
  regresar a la zona de `mundo/poblado.gd`.
- `nucleo/maniobras_de_combate.gd`: patrones por rival y reglas de daño.
  `interfaz/combate_de_prueba.gd`: turnos, pronóstico, vida y resultados.
  `efectos/gestos_de_combate.gd`: postura, embestidas, chispas y números.
- La placa dorsal del lagarto está en `arte_fuente/placa_dorsal_lagarto.blend`.
  Godot carga la exportación OBJ desde `fauna/modelos/`.
- `shaders/luz_toon.gdshaderinc`: la luz por bandas que incluyen todos los materiales.

## 6. Cómo ejecutar y verificar

    G=/Applications/Godot.app/Contents/MacOS/Godot
    P="/Users/brianbenitez/Downloads/Proyectos/JUEGO EMI"

    # Revisar que el editor carga sin errores (debe imprimir 0)
    "$G" --headless --path "$P" --import 2>&1 | grep -c -E "ERROR|WARNING"

    # Pruebas con entradas simuladas y capturas (abre una ventana unos segundos)
    "$G" --path "$P" -s "$P/herramientas/captura.gd" -- <carpeta_de_salida> <modo>

F5 abre el menú principal. Para jugar la isla, abrir `mundo/terreno_de_prueba.tscn`
y pulsar F6. Los modos de `herramientas/captura.gd` usan la isla.

- `vista`: una captura del inicio.
- `prueba`: caminar, salto (1,57 m), doble salto (2,91 m), cámara, recorrido
  de rocas y regreso desde el agua.
- `encargo`: el encargo del pescador completo, con combate, defensa y huida.
- `guardia`: la hostilidad por nivel y el encargo de los Asaltantes Klaimyr.
- `retrato`: el protagonista de cerca en siete poses.
- `arboles`: cantidad, claros, choque con el tronco, ventana en el follaje.
- `pixel`, `escalas`, `arranque`: miden el tamaño real del píxel.
- `cenital`: la isla desde arriba, con una tabla de alturas.

Las pruebas imprimen sus resultados por consola. Los modos `encargo` y
`guardia` también devuelven un código de error si falla alguna comprobación.
Las capturas se guardan reducidas a 1600 píxeles de ancho. Con `--headless`,
los modos de movimiento y encargos ejecutan sus comprobaciones sin capturas.
Las herramientas `-s` tienen el guardado automático desactivado.

Prueba aislada de guardado (no toca la partida real):

    "$G" --headless --path "$P" -s herramientas/prueba_guardado.gd -- /tmp/emblema_guardado

Verifica avance parcial, historial, puntos únicos, apoyo seguro, Fauna Anómala,
rescate, respaldo, versión incompatible, fallo de escritura y borrado.
Los argumentos finales `cerrar` y `reabrir`, ejecutados en ese orden con la
misma carpeta temporal, comprueban el cierre y la recuperación entre procesos.

Validación de la ronda de interfaz del 19/11/2026: movimiento, encargo,
guardado, viaje a Albor y comprobaciones de interfaz se ejecutaron sin ventana.
La importación cargó los scripts y el entorno de macOS informó errores al
leer certificados del sistema y al escribir preferencias del editor. Godot
abortó al abrir una ventana y el control de escritorio no fue aprobado.
Quedó pendiente generar e inspeccionar las capturas.

`herramientas/generar_jugador.py` regenera `jugador/jugador.tscn` (ejecutar
desde la raíz del proyecto). Es opcional: la escena también se puede editar
a mano o en el editor, pero entonces el generador queda desactualizado.

Prueba de tamaños de interfaz:

    "$G" --headless --path "$P" -s herramientas/prueba_interfaz.gd

La prueba recorre también pausa, guardado manual, cancelación y confirmación
del borrado, diario, controles, mapa, diálogo, combate y menú principal. Para
guardar capturas de las pantallas, correrla con ventana y un directorio de salida:

    "$G" --path "$P" --windowed -s herramientas/prueba_interfaz.gd -- /tmp/emblema_pantallas

El seguimiento mantiene su ancho y ajusta solo el alto al cambiar su mínimo.
No usar `reset_size()` allí: achica el ancho antes de envolver el texto y deja
un alto obsoleto que puede llegar al borde inferior de la pantalla.

Prueba de la primera tanda de Albor:

    "$G" --headless --path "$P" -s herramientas/prueba_albor_encargos.gd

Valida el viaje y sus controles, las tres ofertas, recolección persistente,
cinco cacerías, gruta y entrega. Con ventana y `-- <carpeta_de_salida>` guarda
las vistas del cayo y la gruta. Estas capturas se revisaron el 19/11/2026.
Las pruebas de movimiento y encargo terminaron correctamente, con el aviso
previo de cuatro instancias ObjectDB al cerrar. La importación terminó con
cero errores y advertencias.

Prueba de la investigación de Albor (Dudas razonables → El rostro del engaño):

    "$G" --headless --path "$P" -s herramientas/prueba_intriga_albor.gd

Recorre con interacciones reales las tres consultas, el cuerpo, el sicario, la
nota, guardar y continuar, la acusación y la huida, los dos tablones, el jefe
acompañante, los tres habitantes del portón, huir del profeta y volver a
enfrentarlo, la visión y la misión dorada siguiente. Con ventana y
`-- <carpeta_de_salida>` guarda capturas. Pasó el 19/11/2026 sin y con ventana,
junto con todas las pruebas anteriores (`prueba_albor.gd` necesita ventana y
carpeta de salida).

## 7. Cosas que no son obvias

- **El píxel no pasa de 10 píxeles de pantalla.** Godot limita
  `scaling_3d_scale` a 0,1. En ventanas muy altas, F2 puede no hacer nada.
- **Ratón:** usar `screen_relative`, no `relative`, que cambia con el tamaño
  de la ventana por el modo de estiramiento `canvas_items`.
- **Interpolación de física activada.** Lo que se mueve en `_process`
  (cámara, nubes, globo del personaje) lleva `physics_interpolation_mode`
  apagado. La figura del protagonista se anima en `_physics_process`.
- **Tras cerrar un diálogo o combate hay 200 ms de bloqueo**
  (`Interfaz.ocupada()`), para que la pulsación no haga saltar ni interactuar.
  Una prueba que interactúe antes de ese margen falla sin motivo real.
- **Los scripts `@tool` crean hijos sin dueño** (terreno, árboles): se ven en
  el editor pero no se guardan en la escena. `Arboleda` borra a todos sus
  hijos cada vez que reparte.
- **No escalar cuerpos de física:** a los árboles se les escala solo el nodo `Modelo`.
- **Controles y datos globales de shader** se agregaron con scripts que usan
  `ProjectSettings.set_setting(...)` y `save()`, para que Godot los escriba en
  su formato. Los eventos de entrada llevan `device = -1` (todos los dispositivos).
- **GDScript:** `:=` no infiere tipo desde valores sin tipo (por ejemplo,
  propiedades de un `InputEvent` genérico o el resultado de un `if` en línea
  con arreglos); en esos casos, declarar el tipo.
- **Nubes sin sombra a propósito:** sus sombras rectas parecían otro tipo de suelo.
- En el shader de follaje, la ventana y los huecos se saltan con
  `IN_SHADOW_PASS`, para que las sombras salgan enteras.
- **Capturas con ventana en macOS:** si otra ventana tapa la de Godot, macOS
  deja de dibujarla y `await RenderingServer.frame_post_draw` espera para
  siempre (la prueba queda colgada). Las pruebas con capturas ponen la ventana
  `always_on_top`, `unfocusable` y `mouse_passthrough`: se dibuja siempre y no
  le roba el foco ni el ratón a quien usa la computadora.
- **Fuente pixel:** Pixelify Sans solo sale nítida en múltiplos de 20 px (20
  para todo, 40 para títulos; la negrita no queda pareja a 20). Está importada
  sin suavizado ni posicionamiento subpíxel, y `Pixelado` amplía la interfaz en
  pasos enteros (`content_scale_stretch`); si la ventana es más chica que
  1280 × 720, vuelve a la escala fraccionaria para que todo entre. Los controles
  del HUD usan filtro de textura "nearest".
- **Nombres de los personajes:** cada `DadorDeEncargos` oculta sus `Label3D` y
  entra al grupo `personajes_con_nombre`; `RotulosDePersonajes` dibuja el nombre
  en 2D (`mostrar_nombre = false` para no mostrarlo).
- **Primera importación en una copia nueva:** el tema carga los marcos antes de
  que se importen y Godot avisa "Failed loading resource" una sola vez; la
  segunda importación da 0.
- **Figuras de la investigación de Albor:** el acompañante, la víctima y la nota
  no son sólidos (`HabitanteDeIntriga.solido = false`); si lo fueran, el brazo
  de la cámara chocaría con el jefe que camina detrás del protagonista.

## 8. Lo que no se probó

- Clic real del ratón (captura del cursor y botones del diálogo) y mando físico.
- Fluidez de las animaciones y del viento en movimiento: solo se revisaron
  cuadros sueltos.
- Exportar el juego y correrlo en otra máquina o sistema.

## 9. Cómo trabaja el usuario

- Escribe en español rioplatense, con pedidos breves ("dale", "continúa").
- Prefiere que se avance y se le muestre el resultado con capturas antes que
  responder preguntas; solo preguntarle lo que de verdad sea decisión suya.
- Sigue la sesión también desde el teléfono (Remote Control activado).

## Actualización local · 19/11/2026

El frente actual es la adaptación del duelo Especialista/Uscita a nuestras reglas previas, conservando Godot y la exploración 3D por decisión del creador. Este anexo sustituye para Uscita las reglas de preparación que consume turno, defensa que reduce daño e iniciativa aleatoria descritas arriba. Los demás encuentros permanecen legacy. Punto de reanudación: ESTADO_Y_PROXIMOS_PASOS.md. Detalles y pruebas: COMBATE_V2_GODOT.md. Sin push ni cambios de canon.

## Portavoz Klaimyr · 19/11/2026

La autorización actual del creador reemplaza la restricción anterior de no mostrar cola para el Portavoz: pidió adaptar en 3D las imágenes aprobadas. jugador/modelos/portavoz_klaimyr.tscn y figura_klaimyr.gd aportan cola, armadura y tridente, conservando el contrato Figura y la física del jugador. La adaptación visual sigue abierta a revisión; jugador_encapuchado.tscn conserva el anterior. No se modificaron reglas ni el Documento Maestro. Ver PORTAVOZ_KLAIMYR_3D.md.
