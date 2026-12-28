# Estado del frente Godot

**HUD de combate, Ficha y movimientos en el juego principal.** Atacar y Defender, las habilidades y Ficha se centran en tres espacios propios. Conserva los avisos al intentar una acción y las ayudas por clase. Incluye el balanceo de reposo, el paso corto de ataque y los apoyos de la fauna. Arranque y 60 comprobaciones funcionales correctos en ambas copias, sin ventanas. Mismo acceso habitual. Respaldo codex/respaldo-hud-aca8d27.

**Prólogo de Kharzun y armas de sus rivales incorporados al juego principal.** Incluye la Forja y el patio, el foco del Aliento invertido, la huida y la precarga de Salbruma. Los dos aspirantes llevan armas de práctica y sus poses correspondientes. El Veterano y El Marcado usan espadas provisionales sujetas a la mano en la arena. Pasaron 204 controles, la compilación y el arranque sin ventanas. Mismo acceso habitual. Respaldo codex/respaldo-kharzun-eaa0095.

**Bajíos y avisos de los vecinos incorporados al principal.** El sendero pierde las rocas y los mosaicos; la vista desde Junco comparte los nuevos manchones. Los vecinos recuerdan qué charlas ya se iniciaron. Arranque correcto en el principal y 108 comprobaciones en la copia aislada. Mismo acceso habitual. Respaldo codex/respaldo-bajios-9ad09af.

**Primera guía del Veterano y signos de diálogo de Kharzun integrados al principal.** Tras la primera charla, el Veterano guía a la Forja al salir de la posada. Los diálogos pendientes usan el globo de Salbruma, que desaparece al iniciar la conversación y conserva su lectura al cargar. Arranque y 216 comprobaciones correctos sin ventanas. Mismo acceso habitual. Respaldo codex/respaldo-veterano-fa907f5.

**Entrada de la Cueva Prohibida integrada al principal.** La Bóveda recibida reemplaza la fachada provisional de Kharzun. Arranque y 106 controles de módulos y colisiones correctos sin ventanas. Mismo acceso habitual. Respaldo codex/respaldo-boveda-3f41fc2.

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

**Integración completa realizada al juego principal `564c37c`:** cueva, encuentro de tres rondas, salvación, acabado de Blender/Kharzun y menú actual, más la nueva salida temporal en la puerta de la habitación tras despertar. E ofrece Salbruma (prueba), salir a Kharzun o quedarse. Se conserva el progreso `posada`, sin completar la huida. 153 controles de preparación aislada y 322 en la carpeta principal, más arranque, aprobados sin ventanas. Guardados originales, lanzador y proyecto conservados; respaldo `260547c`. Guía actual del principal: `INTEGRACION_CUEVA_Y_KHARZUN_PRINCIPAL.md`. Las entradas anteriores que lo dejan aislado son antecedentes; no se publicó en GitHub ni se gastaron créditos.

**Menú trasladado al juego principal por pedido del creador:** los cuatro archivos de portada de `ab902a0` quedaron integrados en `260547c`, con corriente 5 s, burbujas 5/7/8 s y título reducido. 205 controles ligeros y arranque aprobados en la carpeta principal; partidas idénticas y lanzador conservado. La cueva y el acabado de Kharzun de esta copia siguen aislados. La referencia anterior `a6a5373` permanece como respaldo; las capturas de esta muestra describen su momento de revisión, anterior a esta integración parcial. Sin ventanas nuevas, créditos o publicación remota.

**Cueva, Kharzun y portada · acabado verificado en copia aislada:** muestra editable de Blender visible, roca/arena/bóveda PBR y perfil pardo conservado; corregido oscurecimiento por SSAO. Kharzun conserva su plano y física con materiales minerales y biseles. Portada con corriente cada 5 s, tres grupos de burbujas cada 5/7/8 s y título menor e integrado. **46 controles gráficos y 287 ligeros aprobados**, última ejecución cerrada sin errores o avisos. [Guía y alcance](CUEVA_KHARZUN_Y_PORTADA_ACABADO.md) · [galería real](arte_fuente/cueva_muestra_blender/revision/index.html) · [prompts Meshy de menos de 400 caracteres](PROMPTS_MESHY_KHARZUN_Y_CUEVA.md). Juego habitual `a6a5373`, lanzadores y partidas originales intactos; sin créditos, integración principal o publicación remota. **Qué es provisional:** muestra artística, arquitectura y figura de El Marcado; sigue pendiente su modelo, denuncia y huida. Las entradas previas que dejaban todo el acabado de Blender pendiente quedan como antecedentes.

**Cueva · revisión visual autorizada completada en copia aislada:** recorrido físico, acceso/regreso E, cámara interior, tres rondas reales, resplandor/fundido y despertar con control, salud previa y objetos conservados. Corregidos paredes omitidas e iluminación local en el combate, encuadre de pies sobre el HUD y EXP durante la salvación. **81 controles gráficos en dos pasadas y 35 ligeros posteriores aprobados**; doce capturas finales seleccionadas. [Galería](arte_fuente/cueva_revision_visual/index.html) · [alcance y resultados](CUEVA_REVISION_VISUAL.md). Base funcional y figura provisional de El Marcado; acabado en Blender después. Ventanas cerradas; juego habitual `a6a5373` y perfiles originales intactos; sin créditos o publicación remota.

**Cueva de Kharzun construida en la copia aislada:** vestíbulo → pasaje → cámara siguiendo el plano aprobado; acceso E y retorno, techo/paredes físicos, agua parda y minimapa local. El Marcado usa el combate actual durante tres rondas completas, cierre tras pasivos, derrota automática sin reintento y salvación por la Marca hasta despertar en la posada. Recuperación ante interrupción/fallo de escritura, sin perder vida previa, equipo o EXP. **174 controles ligeros aprobados y arranque limpio**, sin ventanas. [Cómo probar, alcance y pendientes](CUEVA_MARCADO_V1.md). Figura del caballero y resplandor provisionales; acabado visual en Blender pendiente. Versión habitual `a6a5373`, perfiles habituales y lanzadores intactos; sin créditos ni publicación remota.

**Cueva y salida provisional a Salbruma:** plano compacto V1 preparado para revisar antes de construir. Aprobados combate actual de tres rondas con salvación por la Marca y huida mediante viñetas; El Marcado y el transporte siguen pendientes. Tras aceptar el encargo, hablar otra vez con Antico ofrece «Continuar a Salbruma (prueba)»: conserva personaje y deja cueva/huida pendientes. **58 controles sin ventanas aprobados en la copia aislada y 50 en la carpeta principal**, incluidos diálogo previo, traslado, cancelación, fallos y guardado. Integrada al mismo acceso habitual, arranque correcto y guardados originales sin cambios; base estable `a8111b5` conservada. [Guía y plano](KHARZUN_CUEVA_Y_SALIDA_PROVISIONAL.md). Sin 3D nuevo, importaciones globales, créditos ni publicación remota.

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

**Krabchio / Domador / cacerías / autoguardado · 16/12/2026:** diseños de ambas variantes aprobados; [cuatro vistas individuales por variante y ZIP verificados](arte_diseno/fauna/krabchio_variantes_20261216/vistas_meshy/LEEME.md). Pendiente recibir su 3D, sin gastar créditos. [Ajustes jugables implementados](AJUSTES_DOMADOR_CACERIAS_20261216.md): especiales +30 % con colisiones y arena; autoguardado 120 s; Rastreo certero/medio daño/dos turnos bloqueado por marca, básico + Acoso y renovación solo tras Vínculo (confirmado por creador). Látigo fijo+3, asaltantes N2/PV18/fijo+1, Capitán PV24, cifras provisionales editables. 178 controles sin ventanas aprobados y muestra de 24 duelos con mediana 3/2 turnos, un caso 6. Sin Play Mode/debugger nuevo ni partida habitual; límites de alcance y antecedentes de memoria en guía. Reiniciar sin Nueva partida. Próximo: valoración en juego y recibir modelos del creador; Desgarracarnes especial/anómalo siguen pendientes de diseño. Sin publicación remota.

**Personajes para Meshy y Krabchio · 16/12/2026:** [Bardo y Falso Profeta](arte_diseno/personajes/bardo_profeta_meshy_20261216/LEEME.md): cuatro vistas por personaje, pose neutra, laúd aparte y dos ZIP verificados. Los modelos actuales no cambian; generación 3D futura a cargo del creador. [Krabchio especial/anómalo v1](arte_diseno/fauna/krabchio_variantes_20261216/LEEME.md) propuestos, pendiente devolución antes de vistas: veterano con pinza dominante/cristales gastados y anómalo violeta/ámbar. No consolidar como canon ni crear reglas por su aspecto. Diez PNG verificados, sin motor/debugger, créditos ni cambios jugables. Desgarracarnes especial/anómalo siguen pendientes.

**Serrabeak · patas y alas · 16/12/2026:** resuelta la flexión lateral inestable mediante plano fijo del codo; paso con recuperación suave y apoyo acompasado. Plegado de hombro/codo más abierto mantiene separados los abanicos principales de alas. 210 controles aprobados y revisión gráfica con permiso vigente/perfiles aislados. [Video nuevo de 23,27 s y seis capturas](arte_fuente/serrabeak_patas_alas_20261216/galeria.html); [guía y límites](SERRABEAK_PATAS_Y_ALAS_20261216.md). Cambian los cinco clips, malla y rig de reposo conservados. Sustituye las afirmaciones inferiores sobre conservar marcha/carrera/derrota. Procesos cerrados; siguiente: valoración del creador sobre el movimiento corregido, sin ampliar por inferencia a vuelo o nuevas mecánicas. Reiniciar sin Nueva partida; sin créditos ni publicación remota.

**Serrabeak · movimiento más marcado y video · 16/12/2026:** corregida la escasa diferencia visual señalada por el creador: miradas/alas ampliadas y ataque con pico ~43 cm más bajo durante la preparación. 23 controles específicos + 170 del lote aprobados, midiendo el apoyo del juego. [MP4 de 21,6 s y capturas vigentes](arte_fuente/serrabeak_movimiento_20261216/galeria.html); incluye repetición lenta, marcha, carrera y derrota. [Guía y valores editables](SERRABEAK_REFERENCIA_20261216.md). Fuente, malla y datos de caminar/correr/derrota conservados; reglas/guardado intactos. Revisión gráfica autorizada, perfiles temporales, procesos cerrados. Pendiente valoración artística del creador sobre esta amplitud nueva. Sin publicación remota.

**Serrabeak · referencia de movimiento · 16/12/2026:** aplicados reposo más pausado, miradas, ajustes de alas y ataque de pecho/cuello con apoyo estable, a partir del video aportado. Corregida mezcla de poses en el adaptador compartido. 20 controles específicos + 170 del lote aprobados y 16 capturas; revisión gráfica con permiso vigente, perfiles temporales y procesos cerrados. [Guía, galería y parámetros](SERRABEAK_REFERENCIA_20261216.md). Caminar/correr/derrota y malla idénticos por comparación; reglas y guardado conservados. Adaptación artística provisional para revisar en juego. Reiniciar sin Nueva partida; sin créditos ni publicación remota.

**Fauna Meshy · lote integrado · 16/12/2026:** incorporados los ocho modelos recibidos con reposo, caminar, correr, ataque y derrota; rig delantero de Serrabeak y patas independientes de pinzas en Krabchio reparados. 335 controles aprobados, incluidos cuatro duelos de cacería y continuidad; 40 capturas y muestra de aventura ~33 FPS en RX 580. Autorización expresa para gráficos/pruebas pesadas y perfil habitual intacto. [Guía, galería y evidencia](LOTE_FAUNA_MESHY_20261216.md). Animación artística todavía provisional; diseños de especiales/Anómalos de Krabchio y Desgarracarnes pendientes. Uscita común conserva clips, guardado/reglas/timers conservados. Certificados y aviso previo de 75 objetos al cerrar dos cargas no resueltos. Reiniciar sin Nueva partida; sin créditos ni publicación remota.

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

**Hacha · pendiente resuelto · 15/12/2026:** recorrido y regreso corregidos manteniendo agarre/cierre. Geometría completa sobre el plano de apoyo del personaje y vuelta desde la pose visible, controles editables; sin alterar daño, temporización, mandoble, GLB o guardado. 329 controles aprobados y gráfica autorizada inspeccionada/cerrada, perfil aislado; aviso de certificados sin errores de script observados. [Guía vigente](MODELO_MESHY_KLAIMYR.md). Capturas en Codex/Revisiones/Hacha_Recorrido_20261215. Sin Meshy o importaciones.

**Antecedente resuelto en el pase superior:** en la revisión de dedos se había observado que el hacha atravesaba el suelo al final del descenso nativo. Se conserva como registro del problema que motivó la corrección.

**Cierre real de manos · 15/12/2026:** resuelto el pendiente de manos siempre abiertas con dos deformaciones de dedos/pulgar en el modelo, eje de palma correcto y giro de muñeca repartido al antebrazo. Reposo bajo y cortes fuente conservados; manos libres/nado se abren y copias no se afectan entre sí. 308 controles aprobados y banco gráfico autorizado inspeccionado/cerrado; importación de un GLB aislado, no global. Sin errores de script observados, aviso de certificados. [Guía vigente](MODELO_MESHY_KLAIMYR.md). Siguiente: revisar ajuste al recibir nuevas armas y clips por clase; rig independiente de falanges sigue siendo futuro. Sin Meshy/créditos ni partida habitual; reiniciar juego para ver el modelo nuevo.

**Bárbaro · reposo relajado · 15/12/2026:** captura del creador permitió corregir el reposo que aún usaba clavículas T/objetivos altos. Clavículas bajas en neutral, manos a cintura y codos bajos para mandoble/hacha; segunda mano bajo guarda y opuesta. Marcha pesada con sólo 2 cm de elevación. Todo editable; clips fuente, cuerpo y reglas intactos. Banco gráfico autorizado inspeccionado; 106 + 141 controles aprobados, sin errores de script observados y con aviso de certificados. [Guía actualizada](MODELO_MESHY_KLAIMYR.md). Siguiente pendiente: cierre real de dedos y clips específicos; no regenerar cuerpo por usar T. Perfil habitual intacto, ejecuciones cerradas.

**Revisión gráfica autorizada · 15/12/2026:** banco con modelo/equipo real y perfil aislado. Poses procedurales acercan el equipo al alcance anatómico; extensión observada 1,482→1,071 aprox. Escudo/arco verticales en marcha, maza/hojas hacia abajo y asta hacia fuera. 106 + 127 controles finales aprobados; sin errores de script observados, aviso de certificados. [Informe vigente](AUDITORIA_PROTAGONISTA_20261215.md). Próximo: dedos y clips por arma; apoyos de pies en desniveles pendientes de aventura. Sin generaciones Meshy ni cambios de reglas; ejecuciones terminadas. Permiso gráfico específico de este chequeo, mantener consulta previa en futuras tareas.

**Auditoría del protagonista y clases · 15/12/2026:** arreglados agarres físicos tras carrera/cambio de equipo y aproximación del Pícaro/Domador en arena; descripción del Domador vigente. 245 controles aprobados sin ventanas y con perfil aislado; sin errores de script observados, aviso de certificados del anfitrión. [Informe rector](AUDITORIA_PROTAGONISTA_20261215.md). Próximo recomendado: poses y clips específicos de armas sobre el rig actual; dedos, deformaciones y apoyos requieren revisión visual autorizada. Modelos futuros a cargo del creador; referencias aprobadas conservadas. Sin generación Meshy, debugger o pruebas pesadas en este pase.

**Compañero · vistas individuales v4 para Meshy · 15/12/2026:** se verificó en ayuda/API oficiales que Multi-View admite cuatro imágenes por carga; el creador eligió frente/izquierda/espalda/derecha. Preparados 16 PNG independientes sin rótulos, cuatro por etapa base/N4/N7/N10, desde las referencias neutrales v3; corregidas coherencia de colmillos y laterales. [Galería e instrucciones](arte_diseno/companero_domador/vistas_meshy_20261215_v4/LEEME.md), prompts/procedencia, ZIP general y uno por etapa en Codex/Entregas. Arte inspeccionado y archivos/dimensiones/hashes/ZIP verificados; no se creó modelo, ni se gastaron créditos Meshy, ni se abrió motor/debugger. V3 conserva el diseño; usar v4 como entradas separadas. No mezclar evoluciones. Las armas siguen aprobadas y pendientes de producción 3D, sin repetir esas aprobaciones.

**Compañero · referencias neutrales v3 · 15/12/2026:** por pedido del creador se eliminan giros de cabeza y apoyos en paso: base/N4/N7/N10, una lámina por etapa, con ambos perfiles, frente y espalda. Cabeza alineada, apoyos parejos y cola corta relajada; identidad/evoluciones preservadas visualmente. [Índice y prompts](arte_diseno/companero_domador/neutro_20261215/LEEME.md), cuatro PNG 1536 × 1024 verificados y ZIP v3 en Codex/Entregas. V2 con tres cuartos pasa a antecedente. Sin 3D, motor/debugger/importaciones/pruebas pesadas o créditos Meshy. Valoración del creador pendiente. Además quedan **aprobados los once diseños de armas**, con presupuesto T3 + Meshy 7 PBR 2K de 231 créditos ya autorizado; producción 3D aún sin iniciar mientras se atiende este pedido de referencias. No volver a pedir esas aprobaciones salvo cambios de alcance/costo.

**Once armas · láminas para revisar · 15/12/2026:** el creador aprobó el kit completo T3 + Meshy 7 PBR 2K por 231 créditos y pidió ver los diseños antes del 3D. Once PNG individuales 1024 × 1536, numerados y agrupados por clase, con prompts/procedencia y [galería local](arte_diseno/armas_clases_20261215/galeria.html). Escudo vigente v2, de una sola pieza; v1 sólo como antecedente. ZIP en Codex/Entregas. Arte inspeccionado y copias/dimensiones/hashes verificados. **Esperar revisión visual antes de generar modelos**; cero créditos Meshy gastados en este paso. Sin motor/editor/debugger, pruebas/importaciones o cambios jugables. Guía [ARMAS_MESHY_PLAN.md](ARMAS_MESHY_PLAN.md).

**Agarre de escudo y marcha con equipo · 15/12/2026:** corregida la orientación de la mano izquierda del rig Meshy al sujetar el escudo y añadido su maneral físico. Marcha con brazos más bajos: armas de una mano/escudo acompañan el clip, armas largas conservan apoyo sobre el mango y portado junto al cuerpo; mezcla y medidas editables. Guardia, estadísticas, originales y partida habitual conservados. 106 controles sin fallos en perfil temporal y sin ventanas/debugger; valoración visual del creador pendiente. Propuesta de once armas únicas y presupuesto consultado en [ARMAS_MESHY_PLAN.md](ARMAS_MESHY_PLAN.md): T2/T2.5 176, T3 231 créditos por el lote con textura 2K/tamaño. No se crearon imágenes/modelos ni se gastaron créditos; generación pendiente de elección/aprobación.

**Equipo Meshy activo · 15/12/2026:** cuatro apariencias T3 + N1 2K generadas con autorización (presupuesto previsto 84 créditos), ajustadas al mismo rig: peto con hombros, arnés abierto, brazales y protección de cola. Catálogo editable por ID; objetos, premios y Defensa conservados. Originales/referencias y ajustes preservados; prendas simples anteriores como respaldo. Corregido alcance visual de manos en estocadas bajas. 60 controles aprobados sin ventanas y en revisión gráfica breve autorizada; perfiles temporales, sin partida habitual ni publicación remota. Detalle y límites en [EQUIPO_MESHY.md](EQUIPO_MESHY.md). Sustituye las apariencias simples descritas en los antecedentes; medidas/diseños provisionales pendientes de valoración del creador.

**Protagonista Meshy integrado · 14/12/2026:** importación y revisión visual autorizadas expresamente en este turno. Nueva escena predeterminada compartida por exploración, arena e inventario; modelo/texturas del creador, 12 clips originales a 60 FPS más reposo neutral provisional, marcha/carrera y cortes nativos diferenciados para hacha/mandoble. Cola con seis huesos añadidos; cuatro prendas originales ajustadas a su superficie. Armas/reglas/cámara/cápsula/guardado conservados; movimientos sin clip específico mantienen presentación provisional. 53 controles aprobados y capturas revisadas, perfiles temporales, sin partida habitual o publicación remota. Detalle/ajustes/pendientes en [MODELO_MESHY_KLAIMYR.md](MODELO_MESHY_KLAIMYR.md). Sustituye el estado de integración pendiente inferior.

**Nuevo protagonista Meshy · 14/12/2026:** el creador confirma usar el modelo del paquete Emberclaw como protagonista. Auditoría estática: 12 clips a 60 FPS, 28 nodos de hueso, una malla y cuatro texturas 4K; sin cadena de cola ni dedos completos. Catálogo y plan en [MODELO_MESHY_KLAIMYR.md](MODELO_MESHY_KLAIMYR.md). Importación puntual/adaptador/reemplazo pendientes; no cambiar solo el recurso porque animador/equipo anteriores dependen de otro rig. Sin motor/debugger/pruebas pesadas.

**Klaimyr · terminación en punta · 14/12/2026:** el creador corrige la aleta: solicita punta simple, sin aleta terminal. Cinco vistas v3 de cola corta en [índice de referencias](arte_diseno/klaimyr_cola_corta_20261214/LEEME.md), con prompts/procedencia y ZIP actualizado en Codex/Entregas. Sustituye la terminación acuática de v1; originales intactos, revisión visual del creador pendiente. Sin integración 3D, motor/debugger/pruebas.

**Klaimyr · colas más cortas · 14/12/2026:** cinco referencias adjuntas editadas por separado, conservando aleta e identidad visual. Copias PNG 1024 × 1536, prompts y procedencia en [índice de referencias](arte_diseno/klaimyr_cola_corta_20261214/LEEME.md); ZIP de cinco PNG en Codex/Entregas. Originales intactos; pendiente valoración del creador. Sin cambios al juego/modelos, motor/debugger o pruebas.

**Perspectivas v2 · colas más cortas · 14/12/2026:** pedido aplicado a base/N4/N7/N10 y a sus cuatro vistas, manteniendo cuerpo/rostro/colmillos/paleta. Cuatro PNG v2 independientes y prompts/hashes en el índice de `arte_diseno/companero_domador/perspectivas_20261214`; ZIP `Companero_Domador_Perspectivas_20261214_v2_cola_corta.zip` en Codex/Entregas. V1 y comparativas preservadas como antecedentes; usar v2 para la cola al modelar. Arte inspeccionado y copias/dimensiones verificadas, sin motor/debugger/pruebas/importación o cambios jugables. Siguiente paso: revisión del creador/modelado externo; DOMADOR_Y_CACERIAS.md.

**Perspectivas listas para modelado · 14/12/2026:** creador valora v2 y pide una imagen por nivel para llevarlas a 3D. Entregados cuatro PNG independientes de 1536 × 1024 (base/N4/N7/N10), cada uno con frente/perfil/espalda/tres cuartos. Índice/prompts/procedencia/hashes en `arte_diseno/companero_domador/perspectivas_20261214/LEEME.md`; ZIP en Codex/Entregas. Referencias ilustradas, medidas/bonos/nombre y reglas posteriores siguen abiertos. No modelos, integración o cambios jugables; sin juego/editor/debugger/pruebas/importación. Siguiente paso del creador: producir 3D con estas referencias; guía DOMADOR_Y_CACERIAS.md.

**Evoluciones visuales del compañero · 14/12/2026:** creador acepta dirección base y propone N4/N7/N10 para revisar; luego solicita una mutación mayor hacia tigre dientes de sable. V2 vigente en `arte_diseno/companero_domador/evoluciones_20261214/LEEME.md`: colmillos progresivos, rostro/orejas más de tigre, rayas y pecho/antebrazos potentes; misma identidad/paleta inicial. V1 histórica conservada. Formas/hitos/medidas pendientes de revisión, sin bonos o habilidades posteriores. Imágenes/prompts/hashes fuera de importación; sin juego/editor/debugger/pruebas, gameplay/3D intactos. Siguiente paso: feedback sobre v2; guía DOMADOR_Y_CACERIAS.md.

**Lámina del compañero · 14/12/2026:** propuesta A generada por pedido del creador, tomando referencias aprobadas de fauna/habitantes. «Rastreador de ribera»: cuadrúpedo felino, rostro angular/atento, patas anchas, cola fuerte y paleta pizarra/arena. Lámina multivista y rostro, copia/prompt/procedencia en `arte_diseno/companero_domador/propuesta_a_20261214/LEEME.md`, excluido del motor. Especie/nombre/diseño pendientes de revisión, no canon ni 3D aprobado; gameplay intacto. No juego/editor/debugger o pruebas. Siguiente paso: revisar la propuesta con el creador y refinar antes de modelar. Guía DOMADOR_Y_CACERIAS.md.

**Título con más presencia · 14/12/2026:** opacidad 0,38 y refuerzo fino 0,15 editables, solo para el título; máscara/ocultación parcial y fondo oscuro conservados. 82 controles y medidas de tres formatos sin errores/advertencias finales, perfil temporal/audio Dummy; sin ventanas/debugger/render o pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; valoración visual pendiente. Próximo frente indicado por el creador: diseñar acompañante del Domador con formato de las láminas aprobadas. Especie/diseño aún abiertos; no se generó ni integró un animal por inferencia.

**Título tras la cueva · 14/12/2026:** «Proyecto Emblema» integrado como texto Cormorant grande/tenue en el fondo, parcialmente ocluido por la misma máscara irregular del macizo. Comparte recorte/zoom/agua/reloj, con ajuste de tamaño/posición en panorámico; ignora clics y deja opciones sin título. Color/opacidad/colocación editables, ilustración/luz/audio/aventura conservados. 82 controles y medidas de encaje/oclusión en tres formatos sin errores/advertencias finales, perfil temporal/audio Dummy; sin ventanas/debugger/render/aventura/importación/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; valoración visual pendiente. Resuelve la composición de título pendiente inferior.

**HUD/combate con Cormorant · 14/12/2026:** título de las opciones iniciales retirado por pedido del creador; composición detrás de la cueva queda pendiente, fondo intacto. HUD (vida/EXP/encargos/avisos/compañeros/brújula/sigilo/nombres) y combate con fuente compartida/refuerzo de trazo, habilidades multilineales y franja adaptable. EXP/lugar sin superposición; PV legibles. Mecánicas/progreso conservados. 88 controles y mediciones de ocho variantes sin errores/advertencias finales, perfil temporal/audio Dummy; sin ventanas/debugger/escenario/modelos o pruebas pesadas. Guía TIPOGRAFIA_DE_INTERFAZ.md; valoración visual pendiente. Sustituye las exclusiones inferiores del HUD/combate.

**Menú de palabras y tipografía en partida · 14/12/2026:** alcance ampliado por el creador. Inicio sin panel/división/fondos de botón, título 34/opciones 22 y título rozando por abajo la línea horizontal central; selector/confirmación conservan encaje. Pausa, diario e inventario con Cormorant y tamaños legibles (mínimo 20 en inventario), paneles de lectura conservados y desplazamiento si no cabe. Ajustes separados en tipografia_menu/partida.tres; HUD/combate/comercio/tablón y fondo aprobados intactos. 82 controles y medidas de cuatro páginas de pausa/siete pestañas de inventario sin errores/advertencias finales, perfil temporal/audio Dummy, sin ventanas/debugger/aventura. Guía MENU_CUEVA_LA_VOZ.md; valoración visual pendiente. Sustituye el alcance limitado siguiente.

**Tipografía de portada extendida · 14/12/2026:** creador aprobó aspecto de los planos de cueva; pidió Cormorant Garamond en menú inicial y selección solamente. Tema local duplicado con tamaños jerarquizados, incluidas listas desplegables/confirmación/controles; selector desplazable en ventanas pequeñas. Pausa/inventario/diario/HUD y fondo intactos. 82 controles existentes sin fallos/errores/advertencias y medición de ocho subclases/640 × 480, perfil temporal/audio Dummy; sin ventanas/debugger/aventura. Ajustes y detalle en MENU_CUEVA_LA_VOZ.md. Tipografía pendiente de valoración visual; no hay permiso gráfico nuevo.

**Planos de roca · 14/12/2026:** mejora aprobada aplicada al menú: mapa RGB original separa túnel/pared/boca con bordes mezclados, ambiente más atenuado en profundidad y reflejos confinados a cada plano. Retardos 0,45/0,95 s y relieve v2 recuperado solo durante la luz sobre paredes. Oscuridad global, exterior tenue/piso oculto, escala, audio y aventura conservados. 82 controles breves sin fallos/errores/advertencias; SVG importado aisladamente, perfil temporal/audio Dummy, sin ventanas/debugger/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md. Revisión de render/contraste pendiente; no inferir permiso gráfico.

**Detalle exterior recuperado · 14/12/2026:** el creador no veía los alrededores tras el ajuste anterior: v3 ya los tenía casi negros. Ahora se conserva v3 para la cueva y se recupera el exterior de v2, mismo encuadre, mediante capa independiente y máscara natural. Exposición 0,14/gamma 0,72 editables; suelo de esa capa oculto por separado. Cueva, cadencia, algas, audio y portada conservados. 76 controles breves sin fallos/errores/advertencias; PNG importado aisladamente, perfil temporal/audio Dummy, sin ventanas ni aventura. Guía MENU_CUEVA_LA_VOZ.md. Contraste en pantalla pendiente; sustituye el ajuste escalar insuficiente siguiente.

**Alrededores tenues · 14/12/2026:** residual exterior 0,025→0,06 por pedido del creador. Se insinúa más el entorno sin cambiar luz/escala de cueva, piso oculto, algas/agua, audio o portada. 74 controles breves sin errores/advertencias, perfil temporal/audio Dummy y sin ventanas/sonido físico/aventura/importaciones. Guía MENU_CUEVA_LA_VOZ.md; contraste visual pendiente. Sustituye el residual inferior.

**Algas y corriente · 14/12/2026:** pedido aplicado: tres grupos RGBA originales con balanceo de puntas/raíces ancladas, refracción muy leve con corrientes lentas combinadas, acercamiento 1,24 (+8,8 % sobre el último) y exterior residual 0,025 para insinuar muy poco el fondo. Máscara natural y piso oculto, luz lenta/irregular y sonido conservados. Parámetros/colocaciones editables. 74 controles breves sin errores/advertencias; PNG importado aisladamente, perfil temporal/audio Dummy, sin ventanas/sonido físico/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md y procedencia del arte. Calidad de movimiento/contraste pendiente de valoración visual; sustituye escala y fondo absoluto inferiores.

**Menor velocidad de luz · 14/12/2026:** duraciones 2,8–4,6 s y separación interna 0,7–1,5 s por pedido del creador. Brillo/irregularidad, planos, audio, contorno y escala conservados. 67 controles breves sin errores/advertencias, perfil temporal/audio Dummy y sin ventanas/sonido físico/aventura/importaciones. Guía MENU_CUEVA_LA_VOZ.md; valoración visual pendiente. Tiempos anteriores inferiores históricos.

**Cueva mayor · 14/12/2026:** acercamiento centrado editable 1,14; imagen/contorno/planos/partículas comparten encuadre, sin regenerar arte o tocar luz/cadencia/audio/portada. 67 controles sin errores/advertencias, perfil temporal/audio Dummy y sin ventanas/sonido físico/aventura/importaciones/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; percepción de escala pendiente de valoración visual.

**Esencia de La Voz · 14/12/2026:** propuesta aprobada aplicada al menú: núcleo marfil/reflejos fríos, iluminación escalonada fondo–pared–boca y resonancia original rara/discreta con silencios amplios. Identidad compartible preparada para visiones/Tableta, sin alterar esas escenas ni el canon. Arte, contorno, piso oscuro y flujo conservados. 66 controles breves sin errores/advertencias; perfil temporal/audio Dummy, WAV aislado, sin ventanas/sonido físico/aventura/pruebas pesadas. Guía [PRESENCIA_DE_LA_VOZ.md](PRESENCIA_DE_LA_VOZ.md). Revisión audiovisual real pendiente de permiso/valoración.

**Contorno de roca sin óvalo · 14/12/2026:** reemplazada máscara elíptica por SVG trazado sobre las rocas de la imagen v3, con borde suavizado. Compartido por shader y partículas, alineado con recorte/distorsión. Textura reemplazable en ajustes; sin modificar luz/velocidad, imagen, piso o portada. 57 controles breves sin errores/advertencias; importación aislada de un SVG, perfil temporal y sin ventanas/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md. Valoración visual pendiente; radios/óvalo inferiores históricos.

**Solo cueva y luz más lenta · 14/12/2026:** región de cueva más ceñida (radio 0,32 × 0,29), exterior a 0,001 y ocultación aplicada después de la luz y también a partículas. Piso/exterior no se revelan al centellear. Destellos 1,4–2,6 s/separación 0,4–1 s, irregularidad conservada. Imagen, iluminación interior, encuadre y portada intactos. 55 controles sin errores/advertencias, perfil temporal, sin ventanas/importación/aventura. Guía MENU_CUEVA_LA_VOZ.md; valoración visual pendiente. Sustituye parámetros inferiores.

**Luz lenta y fondo separado · 13/12/2026:** destellos 0,55–1,15 s, subida/caída más suaves y separaciones 0,22–0,65 s, conservando irregularidad. Destello 0,60/reflejos 4,6; contornos de roca a 0,44 y exterior a 0,06 mediante región/umbral de textura editables. Piso, imagen, encuadre y portada intactos. 54 controles breves sin errores/advertencias, perfil temporal y sin ventanas/importaciones/aventura. Guía MENU_CUEVA_LA_VOZ.md; contraste visual pendiente de valoración. Cifras previas inferiores históricas.

**Luz intermitente · 13/12/2026:** pedido aplicado: grupos aleatorios de uno/dos/ocasionalmente tres destellos, duraciones/intensidades/separaciones variables y pausas oscuras de 2–7 s. Sustituye el doble fogonazo fijo; semilla local aleatoria al abrir, reproducible si se configura. Pesos/rangos editables; techo de luz, piso oculto y portada intactos. 53 controles ligeros aprobados, perfil temporal y sin ventanas/importación/aventura/pruebas pesadas. Guía MENU_CUEVA_LA_VOZ.md; cadencia visual pendiente de valoración.

**Ajuste de iluminación · 13/12/2026:** por devolución del creador, ambiente algo más legible (0,36/viñeta 0,40) y fogonazo más amplio/intenso (0,48, radio 0,17 × 0,20, reflejos 3,8). Piso oculto, imagen distante y portada conservados. 50 controles ligeros aprobados sin errores/advertencias, perfil temporal y sin ventanas/importación/aventura. Guía MENU_CUEVA_LA_VOZ.md; valoración visual pendiente. Sustituye las cifras anteriores del bloque siguiente.

## Cueva abisal distante y sin piso · 13/12/2026

Nuevos pedidos incorporados: vista más alejada, siluetas/nocturnidad y suelo indescifrable. Nueva imagen v3 de ensayo, conservando el original aprobado. Ambiente 0,24 y viñeta 0,48; primer plano se pierde en oscuridad incluso durante destellos. Efecto difuso aceptado conservado, radio ajustado al túnel distante; burbujas menos luminosas. Acceso sin marco/navegación intactos.

50 controles breves aprobados sin errores/advertencias; un único PNG importado en proyecto mínimo, perfil temporal, sin ventanas/aventura o pruebas pesadas. Guía [MENU_CUEVA_LA_VOZ.md](MENU_CUEVA_LA_VOZ.md) y procedencia/prompts del arte. Imagen mostrada como propuesta; resultado integrado aún pendiente de valoración visual, sin inferir aprobación de esta nueva composición. Antecedentes inferiores conservados.

## Corrección de luz interior · 13/12/2026

El creador rechazó el rayo dibujado: pide únicamente su efecto luminoso. Eliminados filamento/ramas y su lógica. Sustituidos por fogonazos difusos con fuente oculta que aclaran la textura de las paredes, sin figura eléctrica visible. Parámetro de reflejos editable; portada, oscuridad, burbujas y tiempos conservados. 47 controles breves aprobados sin errores/advertencias, con perfil temporal y sin ventanas. No aventura, importación o pruebas pesadas. Guía [MENU_CUEVA_LA_VOZ.md](MENU_CUEVA_LA_VOZ.md). Efecto corregido pendiente de revisión visual; el rayo literal de los bloques siguientes queda rechazado.

## Portada oscura y relámpago · 13/12/2026

Nuevo pedido aplicado: cueva con ambiente al 48 %, bordes oscuros y descarga ramificada en el túnel, dos fogonazos/cola con pausas de oscuridad. Se mantienen burbujas e imagen original intacta. Entrada con solo «Comenzar aventura», sin marco, y apertura posterior del menú habitual; Escape regresa. No se borran/inician partidas al pulsar ese acceso. Parámetros de dramatismo editables.

67 controles ligeros aprobados sin errores/advertencias. Portada vista gráficamente con el permiso actual para este trabajo, perfil temporal y 1280 × 720/30 FPS; registro limpio y ventana confirmada cerrada. No se observó un ciclo completo del nuevo rayo, cuya secuencia pasa los controles; valoración estética pendiente del creador. Sin aventura, importaciones o pruebas pesadas. Guía [MENU_CUEVA_LA_VOZ.md](MENU_CUEVA_LA_VOZ.md). Las cifras/presentación de los bloques siguientes son antecedentes; el permiso gráfico no es permanente.

## Menú · burbujas y luz perceptibles · 13/12/2026

Corregida animación demasiado sutil por devolución del creador: 14 burbujas con contorno ascienden desde el inicio; luz interior se enciende/apaga realmente, atenuando también el brillo pintado, primer pulso tras 0,4 s. Conservados imagen aprobada, centro, oscuridad global y parámetros editables. 37 controles ligeros sin fallos ni errores/advertencias.

El creador permitió expresamente una revisión gráfica puntual: menú observado a 1280 × 720/30 FPS con perfil temporal, burbujas y foco encendido/apagado comprobados. Registro limpio y ventana propia cerrada al terminar. No aventura, importación nueva, pruebas pesadas o partida personal. Guía [MENU_CUEVA_LA_VOZ.md](MENU_CUEVA_LA_VOZ.md). Resultado pendiente de valoración estética del creador; permiso gráfico no permanente. Sustituye la falta de revisión visual de los bloques históricos siguientes.

## Menú con imagen aprobada · 13/12/2026

Tras rechazar el diorama, el creador aprobó la segunda imagen y su animación: cueva centrada, oscura, profunda y sin superficie. Integrada copia exacta a resolución original en el menú habitual, con distorsión mínima, 24 motas lentas y pulso interior localizado. Sustituye el render 3D del fondo por imagen/efectos 2D; no cambia navegación, clases o aventura. Ajustes editables y pausa sin foco/oculto, 30 Hz.

53 controles ligeros aprobados sin errores/advertencias finales; importación aislada de un solo PNG, perfil temporal, sin ventanas/depurador, aventura o pruebas pesadas. Guía vigente [MENU_CUEVA_LA_VOZ.md](MENU_CUEVA_LA_VOZ.md). La imagen está aprobada, el menú animado aún no revisado visualmente; ese ensayo necesita permiso. Las referencias inferiores al diorama describen la versión sustituida. Pasivos ya integrados según el bloque siguiente.

## Cierre de ronda y pasivos · 13/12/2026

El creador confirmó cierre tras ambas acciones, pasivos por Iniciativa del causante y cancelación al producirse la primera baja. Implementado en el motor compartido: Aura/Sangrado/Veneno al cierre, respuestas inmediatas conservadas, duración por cierres y sin principal adicional. HUD con efectos/PV secuenciales y retorno automático que espera la presentación final. Sin alterar cifras de kits, guardados, misiones o jefes. Sustituye el estado de decisiones pendientes del bloque de menú inferior.

515 comprobaciones breves aprobadas, sin errores/advertencias finales, con perfil temporal y sin ventanas, renderizado, aventura o pruebas pesadas. Guía [CIERRE_DE_RONDA_Y_PASIVOS.md](CIERRE_DE_RONDA_Y_PASIVOS.md). Revisión visual del menú/combate y nuevo balance medido pendientes de permiso; no inferir autorización de esta aprobación de reglas. Después puede continuarse el diseño de Mago, cuyo núcleo sigue abierto.

## Menú de la cueva · 13/12/2026

El creador sustituyó la propuesta de costa por la cueva sumergida de La Voz: exterior frontal y relampagueo tenue interior. Primera versión original integrada en el menú habitual mediante diorama 3D independiente: túnel/roca, reflejos lentos, sedimento y luz local irregular, cámara frontal con paralaje suave. Controles al costado, foco/cursor animados, parámetros editables y coste acotado (648 px, 30 fps, sin sombras/aventura). Se conservan navegación, ocho variantes y partidas; no se añade un prólogo ni se cambia el canon.

45 comprobaciones ligeras aprobadas sin errores/advertencias, sin renderizar, capturar, abrir juego/editor/depurador o cargar aventura. Apariencia en pantalla todavía no revisada. Guía [MENU_CUEVA_LA_VOZ.md](MENU_CUEVA_LA_VOZ.md). El pedido paralelo de instancias de combate **sigue pendiente de definir cierre de ronda frente a turno individual y resolución de bajas/pasivos**. No se interpreta el cambio de fondo como aprobación de las reglas propuestas; motor/daños permanecen iguales. Siguiente: resolver esas decisiones antes de modificar la temporización. Pruebas gráficas o pesadas siguen requiriendo permiso.

## Cazador integrado · 13/12/2026

El creador aprobó e indicó implementar el kit propuesto: arco/Agilidad, Disparo de Acecho inmediato +2 Ataque, En la mira para el próximo intento (+1 Ataque); Uscita enseña Pulso (+25 %), Escarión Perforante, Krabchio Repliegue y Desgarracarnes Sangrado. Incorporado a Nueva partida → Explorador → Cazador y a la aventura normal; ocho variantes. Técnicas disponibles sin marca, una principal por turno, premios de cuatro especiales únicos sin EXP de clase. Valores/nombres editables, inventario/Diario/HUD y arco original con animación propia. No se modifican cuerpo aprobado, mapas, fichas especiales, misiones o cifras de las clases previas.

Catálogo/recibos del Explorador reutilizables: v4 distingue variante, v2/v3 conservan Domador. Las recompensas no se convierten entre variantes ni se regalan por subir nivel. 280 controles ligeros aprobados sin errores/advertencias, con perfiles temporales: reglas/JSON, selección y controles reales, agarres mínimos y secuencia sin renderizado, más regresiones. **Sin cargar aventura, abrir gráficos/depurador, importar o simular masivamente.** Prueba integrada de cuatro desafíos preparada pero no ejecutada; prueba física del Domador y recorridos anteriores siguen pendientes de permiso.

Guía [CAZADOR_Y_CACERIAS.md](CAZADOR_Y_CACERIAS.md). Balance y aspecto real todavía por probar, sin afirmar aprobación visual o duración medida. Siguiente: diseñar Bombardero e Ilusionista, sin inventar armas/insignias pendientes ni N5+.

## Duelista N2–4 y Guerrero N4 · 13/12/2026

El creador aprobó cuatro alternativas Duelista en N2, dos pasivas N3 y cuatro alternativas N4. Contrarréplica se activa junto con Parry en una principal, tras un Parry exitoso previo; ventana de dos turnos, una respuesta por turno enemigo, daño completo en cerrada y sin gastar Lecturas. Integrado mediante las elecciones/guardado existentes y ayudas con acierto real. Nueva partida muestra Duelista sin el rótulo de núcleo incompleto; las partidas anteriores dejan los nuevos hitos pendientes. Nombres y cifras de ensayo expuestos.

Guerrero N4 documentado: Buey global desde N4, selector en I y cambio gratuito en combate sin casilla; Cólera/Maestría desde el segundo turno consecutivo. Tres técnicas N4 por estilo y atributo de clase en I → Habilidades; estilos aprendidos conservan sus elecciones. Martillo único, Derribo con inmunidades/carga de jefe, Cambio/Réplica condicionados, Compás/Fijar/Quebranto con ataque inmediato. Se conservan daño fijo 3/5, pasivas N3 y Escorpión; sin inventar mejoras de insignia aún abiertas.

435 controles breves aprobados sin errores/advertencias: reglas, elecciones, JSON, HUD y botones reales con actor mínimo, más regresiones de todas las variantes. **Sin aventura, importación costosa, banco estadístico, gráficos o depurador.** La prueba de aventura Duelista quedó actualizada pero no ejecutada; la comprobación física del Domador también sigue pendiente de permiso. No se afirma balance medido ni aprobación visual nueva. Guías [DUELISTA_JUGABLE.md](DUELISTA_JUGABLE.md), [GUERRERO_NIVEL_4.md](GUERRERO_NIVEL_4.md). Siguiente: acordar núcleo y premios de Cazador; después Bombardero/Ilusionista. No implementarlos con reglas inventadas.

## Tres órdenes y catálogo reutilizable del Domador · 12/12/2026

Confirmados por el creador: Escarión especial enseña Impacto/Tambaleo, Krabchio Ceguera y Desgarracarnes Sangrado. Requieren Rastreado; una principal con látigo y respuesta, sin segundo turno/PV propios. Tambaleo confirma Aturdimiento con un látigo posterior acertado, máximo una acción anulada por pelea, respetando inmunidades y preparaciones no interrumpibles. Veneno queda para una especie futura.

Implementados cuatro recursos de cacería editables, gestor único de puntos, tres escenas/fichas especiales con accesorios de geometría original, recibos v2/v3 compatibles, desbloqueo por especie/nível/Vínculo y órdenes en casillas estables. Diario agrupa pendientes/completadas; I muestra órdenes y HUD su cantidad. N4 de ensayo amplía Rastreado a tres turnos. No se cambian EXP, clases anteriores, daño del Guerrero, fauna común, encuentros narrativos ni mapa/transiciones.

103 comprobaciones ligeras aprobadas: órdenes 38, núcleo previo 29 y motor 36, sin errores ni advertencias. Prueba integrada de colocación/colisión/recorrido/combates/guardar preparada, **pendiente de permiso para cargar la aventura**. No se ejecuta importación costosa, simulación masiva ni prueba gráfica. Guía [DOMADOR_Y_CACERIAS.md](DOMADOR_Y_CACERIAS.md). Siguiente bloque de diseño: Duelista hasta N4 y Guerrero N4; [PLAN_CLASES_RESTANTES.md](PLAN_CLASES_RESTANTES.md).

## Domador, cacería especial y refuerzo del Guerrero · 12/12/2026

Revisadas las cinco clases contra Maestro v66/Progresión v16 e implementación. Cuatro clases y siete variantes en Nueva partida; Domador integrado con látigo original, Marca inmediata, Rastreado, HUD abstracto, primera cacería de clase, Vínculo/Acoso y persistencia. Salud 15 +7,5 exactos por nivel, entero inferior al mostrar. Las clases anteriores conservan sus cifras de Salud y su identidad. Ruta restante y decisiones abiertas en [PLAN_CLASES_RESTANTES.md](PLAN_CLASES_RESTANTES.md).

El creador confirmó Diario y mejora de clase sin EXP extra; después reemplazó las siete bajas por un único ejemplar especial. Primer desafío: Uscita de cornamenta adicional, N1/15 PV/Ag13, en el claro de Bajíos X −2, Z 35. Neutral, retirada/reintento, aparición por descubrimiento/N2, sin respawn después de vencerlo y sin tratarlo como Anómalo. Una victoria sirve también al encargo del pescador activo. Otros especiales/órdenes pendientes de definir premio. Fichas, guardado y contratos reutilizan el motor del juego; no se cambia la malla existente ni se descarga arte.

Refuerzo explícito de Guerrero: daño fijo Especialista 1→3 y Bárbaro 3→5 (+2 por impacto). 2.800 duelos medidos: comunes dentro del objetivo en todas las muestras; Serrabeak mediana 9/8 respectivamente, sin cambiar el jefe. La tabla anterior de balance queda histórica para esos estilos. Domador: núcleo medido en 2.200 duelos con/sin Vínculo; ampliación al nuevo especial detenida, sin conclusión a partir de datos parciales.

442 comprobaciones aprobadas; selección real de las siete variantes, cacería/retirada/continuar, avistamiento con colisión, acceso sin salto y Acoso dentro de la acción. Movimiento/cámara/agua y encargo inicial completos; QA-03 histórico conserva avisos de salida. Informe [DOMADOR_Y_CACERIAS.md](DOMADOR_Y_CACERIAS.md). Sin cambios a project.godot, la escena grande, Documento Maestro, partida personal o remoto.

**Restricción operativa del creador:** tiene otros procesos en vivo. Pedir permiso antes de abrir juego/editor/depurador o cualquier instancia gráfica (incluidas capturas fuera de pantalla), y antes de simulaciones numerosas, importaciones costosas u otras pruebas pesadas. No inferir permiso por usar `--headless`. La instancia gráfica y la medición que seguían corriendo se detuvieron. Las pruebas ligeras permanecen sin ventanas. Regla persistida en AGENTS.md/TRASPASO.md.

Próximo bloque: definir premios/órdenes de los siguientes especiales y completar el tramo temprano de las variantes existentes; después Cazador, Bombardero e Ilusionista. No dar por diseñados sus núcleos ni lanzar otra tanda de balance sin permiso.

## Balance y progresión del Acto 1 · 12/12/2026

Ajustados recursos de prueba: Bárbaro daño fijo 1→3, Duelista 7→4, Asesino 7→2 y aura de Asedio 2→1 por carga. Especialista/Muro, mecánicas de clases, aura automática, atributos/PV y ciclos de Serrabeak conservados. El daño del Guerrero por estilo queda exportado y al cambiar de estilo se restablece correctamente. No se cambiaron fuentes de premios, EXP, objetivos/requisitos ni modelos.

Banco reproducible con elecciones válidas, pasivas y equipo real: 60 casos comunes finales (6.000 combates) con todas las victorias y al menos 95 % dentro del objetivo en cada caso; percentil 90 ≤3 turnos contra inferiores y ≤5 contra iguales. Serrabeak: medianas ofensivas 12/11/11/9/11/9 para Especialista/Bárbaro/Muro/Asedio/Duelista/Asesino. Cuarenta y tres combinaciones/planes adicionales conservan diferencias defensivas (8–15 de mediana); no se declara balance definitivo. Sustituida la herramienta antigua, que omitía pasivas e ignoraba una selección inválida del Asesino.

Auditoría de contratos: 380 controles de cadenas, entregas/recibos, primer conjunto, EXP y carga. Conjunto completo obtenible antes de la emboscada, N3 al cerrar Albor, sin caza extra ni EXP duplicada. Objetivos y desenlace del jefe preparados para aislar los contratos; no es una partida manual completa. Treinta cadenas de emboscada por cada variante completadas sin curativos de inventario, conservando vida entre rivales. Informe y límites: [BALANCE_Y_PROGRESION_ACTO_1.md](BALANCE_Y_PROGRESION_ACTO_1.md). Evidencia fuera del repositorio en `Codex/BalanceActo120261212`; perfiles temporales y sin depurador visible.

Próximo paso propuesto: probar estas cifras jugando y revisar las elecciones defensivas que alcanzan el límite de Serrabeak. Después, acordar hallazgos opcionales que aprovechen los Estribos y sus premios, antes de agregar contenido. Arte definitivo de criaturas, otras clases, economía/forja y Zona 2 siguen fuera de este pase.

Cierre verificado: 872 comprobaciones sin fallos; importación/menú desde el lanzador correctos, movimiento/cámara/agua y encargo inicial completo. Registros finales sin errores de scripts/recursos; QA-03 histórico no se da por resuelto. La herramienta de prueba del cierre mantiene las respuestas de diálogo tras reanudar la visión; no cambia el flujo narrativo del juego. Sin partida personal, depurador visible, assets externos, Documento Maestro o remoto modificados.

## Salto sin efecto sonoro · 12/12/2026

Por pedido del creador, retiradas las llamadas de audio del salto y doble salto en `jugador/figura.gd`, compartidas por el protagonista actual. Animación, impulsos, aterrizaje, pasos y ambiente conservados. Documentado en LEEME. Compilación/menú habitual y recorrido de movimiento/cámara/agua correctos; salto simple 1,57 m y doble salto 2,91 m, con apoyo final. Ensayo base de encargos `ENCARGO_V2_FINAL: true`; conserva el aviso histórico QA-03 de cuatro instancias ObjectDB al cerrar, sin errores de scripts/recursos. Evidencia en `Codex/SaltoSinSonido20261212`; perfiles temporales, sin debugger visible ni partida personal modificada.

El frente de balance propuesto aquí fue abordado en la actualización superior del 12/12. La exploración opcional con Estribos continúa propuesta, sin contenido o premios nuevos inferidos.


## Cierre del Acto 1 y salida de Albor · 10/12/2026

Integrados Nidal–ascenso–meseta, tres pasos físicos asistidos y jefe caprino temporal; Serrabeak en el combate habitual con piedad en la cuarta inmovilización, resolución letal, retirada/derrota/reintento, premios únicos y sin respawn. Tableta con testigos, consulta opcional del Profeta, manifestación pública, Estribos permanentes, entrega dorada, cierre explícito y regreso con fundido. El Bardo no se recluta por ser testigo; la rama hostil no recupera al Maestro. Nueva aventura sin doble salto hasta Estribos; guardados históricos compatibles.

Salida norte de Albor prolongada hacia Praderas/Paso de los Vientos, con sendero propio, rocas, guardia físico mientras falta la cadena y viaje/retorno alejados del pueblo. Casas, servicios y encargos conservados. Guía actual: [CUMBRE_SERRABEAK_Y_TABLETA.md](CUMBRE_SERRABEAK_Y_TABLETA.md). **Sustituye las consultas y el estado de base aislada registrados debajo.**

410 comprobaciones sin fallos y 1.200 simulaciones de combate registradas. El balance sigue provisional: Bárbaro tarda más y Asedio/Pícaros menos que el objetivo ofensivo de 9–12; el informe conserva esas diferencias, sin modificar sus kits ni falsear el resultado. Zona 2, receta de Lágrimas, recursos concretos, inscripción/arte definitivos y comercio pendiente continúan fuera de este pase. Sin debugger visible, descargas o publicación remota.


## Ascenso, Serrabeak y Tableta · base en revisión · 10/12/2026

Preparados dos recortes independientes, tres pasarelas físicas serializables y recuperación de caídas; modelo original revisable de Serrabeak por referencia aprobada. Extensión opcional del motor y HUD habituales para ciclos, carga no interrumpible, mecanismo, obstáculo único y piedad. **Aún sin conectar al juego principal ni cerrar el Acto 1.** No cambia el doble salto ni entrega recompensas reales.

337 comprobaciones específicas/de regresión sin fallos (22 motor, 12 ascenso, 10 interfaz, 293 combate existente). Pendientes respuestas sobre Bardo testigo, Estribos/migración, piedad en 12/15, ficha provisional, visión/premios y convención de rondas. Próximo paso: resolver esas consultas y conectar guía real, Nidal, jefe calibrado, Tableta, guardado y retorno. Alcance, archivos y límites en [CUMBRE_SERRABEAK_Y_TABLETA.md](CUMBRE_SERRABEAK_Y_TABLETA.md). Sin debugger visible, assets externos ni cambios a otros modelos o remotos.


## Agresión al remanente y Maestro de obras · 10/12/2026

Confirmados nombre por oficio y ruptura por agredir al remanente. Integrados aviso previo del Maestro, confirmación con No atacar/Escape como alternativa segura, defensor real con ficha provisional aprobada (N2, 14 PV, F10, Ag8, armadura 1, d4), retirada/reintento y victoria única en la arena habitual. El vínculo se rompe solo al confirmar, se conserva al guardar/cargar y no se restaura con el respaldo público posterior. La vía hostil mantiene pruebas, entrega y continuidad; cancela título/permiso pacíficos. Se conserva la invitación en la vía pacífica. Guía REMANENTE_Y_MAESTRO.md; cifras y textos editables. Sin depurador/editor visible, assets externos, Maestro o remotos alterados.
41 comprobaciones de agresión, cancelación segura, retirada, combate/victoria, continuidad y dos cargas reales, más 6 de decisión pública/invitación pacífica: todas sin fallos. Movimiento/cámara/agua y encargo base completos; ENCARGO_V2_FINAL true. Tres capturas de juego revisadas, sin depurador visible.


## Coherencia y Riscabruna de catorce encargos · cierre 10/12/2026

Por autorización del creador, integrados los seis frentes: reacciones por hitos en Junco/Albor y oficios caprinos; siguiente paso compartido y HUD de todos los activos agrupado por región; presentación común de diálogo/La Voz; medición de desgaste de seis variantes; Riscabruna con catorce encargos, apertura tras M7, cuadrilla, familias, constructor protagonista y decisión pública con compañía narrativa. Los siete recursos históricos, premios y vías mineras se conservan. Figura/nombre por oficio y guion nuevos provisionales, sin kit de combate inventado. Consulta adicional sobre ruptura por hostilidad pendiente; condición desactivada.

Partidas antiguas conservan accesos, entregas, EXP y premios. Los encargos nuevos no se completan retroactivamente; cada entrega local pesa media recompensa de EXP para mantener el presupuesto de los siete anteriores. Guía COHERENCIA_Y_RISCABRUNA_14.md, escenas/puestos en JSON editable y diez capturas de aventura. Sin depurador/editor visible, modelos aprobados reemplazados, assets externos, Documento Maestro o remoto alterados. La cumbre/Serrabeak/Tableta siguen fuera de este pase.

Comprobaciones finales: recorrido urbano 125/125; decisión pública/invitación/Escape 6/6; migración y puestos 52/52; integración de ciudad 81/81; caza/rescates mineros 58/58; tablones/acusación/huida 40/40. Total: 362 comprobaciones sin fallos. Investigación completa de Albor, movimiento/cámara/agua y encargo base completados; ENCARGO_V2_FINAL true. Importación y menú habituales sin errores de scripts/recursos. Diez capturas reales fuera de pantalla y medición de 69.599 combates registradas. Las cifras de desgaste no son pruebas manuales de todas las configuraciones.


## Flujo de encargos y acusación del Profeta · 09/12/2026

Aplicadas las nueve correcciones del creador: Poción de curación con ID/efecto intactos; pescador orienta al tablón y ambos pedidos se aceptan/entregan allí, con premios únicos. Bardo del bosque espera la primera entrega efectiva. Contactos específicos, tablón con exclamación solo por ofertas aún sin tomar, señales amarillas de acopios pendientes, grupos de pendientes/historial y todos los activos en HUD.

Regreso con la nota: desembarco físico, Profeta y tres habitantes, viñeta con referencia aprobada, carrera guiada usando al jugador real hasta el límite de Albor, fundido existente y control en el sendero. Fase/ruta persistentes con carga real durante la carrera; sin repetir acusación ni alterar el resto de la investigación. 40 comprobaciones específicas y 34 de Bardo sin fallos. Guía, archivos y evidencia en FLUJO_ENCARGOS_Y_ACUSACION_ALBOR.md. Sin depurador visible, assets externos, clases, escenas grandes, Maestro o remotos alterados.

## Tablones, acompañante y accesos · 09/12/2026

Integrado el reparto aprobado de anuncios/contactos en Junco, Albor y ambos distritos de Riscabruna. Tablones con lista/historial local y requisitos actuales; consultas previas persistentes sin activar prematuramente objetivos; entregas en los NPC actuales y eventos narrativos conservados. La Voz sigue privada y el hito de llegada a Riscabruna se completa sin buscar un cuerpo. Bardo reclutado en HUD, sin seguimiento físico o E; canciones desde Tab → Compañeros, retrato aprobado en sus diálogos y encuentros previos conservados. Primera presentación con retrato, no viñetas narrativas completas.

Habitantes caprinos orientados hacia accesos; Albor repartido dentro de su extensión actual. Muelles de Albor reconstruidos por extremos para cerrar los huecos de la separación anterior; accesos/rampas y cantos bajos caminables. Revisión geográfica 8 conserva la partida y lleva los guardados anteriores de Albor a su entrada segura. Guía, archivos y pruebas en REVISION_TABLONES_Y_PUEBLOS.md. Sin depurador visible, assets nuevos externos o publicación remota. La ampliación a catorce encargos y las viñetas completas siguen pendientes.

## Acceso a la aventura y prueba del sicario · 09/12/2026

Verificados el lanzador habitual y el menú principal: Continuar utiliza la aventura con sicario buitre y las correcciones recientes ya integradas. Añadido `Probar_Sicario_Buitre.cmd`, disponible también en la carpeta Emblema, para abrir la misma Salbruma junto al rival con un perfil aparte y progreso temporal. El cuerpo aparece ya examinado; E inicia el combate normal. No se reinician partidas ni bajas únicas. Comprobación de arranque, figura, suelo, interacción y elementos recientes sin errores. Guía SICARIO_BUITRE.md. La cadena de catorce encargos y las viñetas siguen pendientes, fuera de esta comprobación de integración.

## Sicario buitre integrado · 09/12/2026

Pedido explícito del creador: cara de buitre, mirada amenazante y el estilo de los vecinos costeros. Nueva cabeza/cuello, pico ganchudo, collar y ojos hundidos; cuerpo civil reutilizado sin modificar su fuente, ropa/paleta propia y mano cerrada sobre una daga acorde a su ficha. Misma figura articulada de 21 huesos en exploración y arena; ficha, ubicación, misión y derrota única intactas. Figura reemplazable en IntrigaAlbor. Generador/fuente/procedencia y siete capturas en SICARIO_BUITRE.md; diseño original nuevo, pendiente del juicio artístico del creador.

15 comprobaciones específicas sin fallos, investigación completa de Albor, regresiones de movimiento/encargo e importación correctas. QA-03 persiste al cerrar algunos ensayos. Sin debugger/editor visible, assets externos o cambios remotos. Próximo bloque narrativo pendiente: viñetas estáticas de personajes/La Voz y elecciones puntuales; también la cadena ampliada de Riscabruna.

## Correcciones costeras y sigilo · 09/12/2026

Cayo ampliado, siete Krabchio reales y cuentas de fauna independientes de 180 segundos, persistentes y pausables; descansar conserva la curación pero no repone. Marcas amarillas de objetivo activo. Albor con 16 % más de separación en X y 12 % en Z, sin escalar/sumar casas, suelo/conexiones/vista compartidos y techo del ayuntamiento con corte por entrada. Revisión geográfica 7 conserva las partidas anteriores. Bastión con tres patrullas opcionales, acopios que cierran el atajo y coberturas de espera; mismo rescate/Capitán y regreso. Guía CORRECCIONES_COSTERAS_20261209.md. Verificado: fauna 49, pueblos 41, sigilo 57 y compatibilidad Riscabruna 80, todas sin fallos; las siete entregas de Albor se recorrieron con combates/interacciones y cinco capturas revisadas. Importación limpia. QA-03 permanece en algunos ensayos históricos.

Sicario: el visual genérico de ese pase fue sustituido por el modelo buitre descrito arriba. Próximo bloque solicitado: personalidad de habitantes/La Voz con viñetas estáticas de diálogo y elecciones puntuales; no confundir con cambiar el arte 3D al estilo cómic descartado. La narrativa de catorce encargos de Riscabruna sigue pendiente.

## Riscabruna integrada en la aventura · 09/12/2026

Por pedido del creador, la aventura habitual sustituye los cuatro sectores visuales anteriores por Carga y Oficios / Canteros y Anclajes: 28 edificios, diez interiores, calzada y recintos aprobados. Reutiliza los siete habitantes originales y la taberna/descanso; mantiene rutas de nodo para misiones y todo el frente minero. No se instancia el controlador de revisión que desactiva el guardado. Perfil visual regional, plano y brújula usan los distritos reales.

Paso y Gruta conservan las siete entregas de Albor. Ramal sur a Canteras desde el distrito bajo y atajo bidireccional desde el alto; pasaje cubierto entre ambos sin rótulo interno. Revisión geográfica 6 migra las cuatro posiciones urbanas antiguas, con reunión del Bardo y sin tocar sistemas/recompensas; coordenadas y estados persistentes de minas conservados.

La integración conserva los siete encargos actuales y deja ambos distritos accesibles como antes. Pendiente adaptar el guion aprobado de catorce, su cierre tras M7, escenas de La Voz/compañero y actividad del distrito alto. No se presenta esa narrativa como implementada. Guía CIUDAD_RISCABRUNA.md; lanzador habitual Jugar_Proyecto_Emblema.cmd → Continuar. El ensayo independiente sigue disponible. Los apartados siguientes son antecedentes y ceden ante esta integración. 298 comprobaciones sin fallos, importación y render de aventura limpios; las regresiones históricas de movimiento/encargo conservan únicamente QA-03. Capturas y evidencia en CIUDAD_RISCABRUNA.md.

## Riscabruna: primera ciudad recorrible construida · 09/12/2026

El creador aprueba las variantes y pide comenzar la ciudad revisando cada edificio, sin limitarla a tres modelos. Construcción independiente Probar_Riscabruna_Ciudad.cmd: dos distritos de catorce solares según el plano, 28 GLB individuales para dieciocho usos, alturas/revoques/cubiertas/galerías/oficios diversos. Dos escenas de solares con modelos visibles y nodos seleccionables para recolocar en el editor. Diez interiores, galería pública abierta, NPC caprinos existentes, taberna con curación, calles/plazas, acopios y límites naturales. Guía CIUDAD_RISCABRUNA.md y ficha REVISION_EDIFICIOS_RISCABRUNA.md.

47 comprobaciones físicas sin fallos: accesos sin salto, cortes de interior/restauración, mobiliario y cierres, ambos fundidos sin rótulos internos/bucles, límites con doble salto, descanso y aislamiento de misiones. Cero solapamientos de envolventes entre edificios; nueve capturas de ciudad y 28 de modelos en Godot, con lámina de revisión. Importación/prueba/render nuevos sin errores o advertencias. Regresiones de movimiento/agua y encargo completas; QA-03 de cuatro ObjectDB sigue en esos ensayos históricos.

La construcción no sustituye aún Riscabruna en la aventura: se mantienen sus siete encargos y guardados. Ambos distritos abiertos en el ensayo; el requisito de la futura misión 7 queda configurable mediante cadena existente. Accesos exteriores reservados, sin fingir conexiones activas. Pendiente revisar escala/actividad, pulir interiores e integrar la ciudad junto con migración/catorce encargos y escenas del compañero/La Voz. Sin editor/depurador visible, assets externos, cambios al Maestro o publicación remota.

## Riscabruna: variedad aprobada para ampliar · 09/12/2026

El creador aprueba la primera muestra y pide más alturas/colores con el mismo sistema constructivo. Biblioteca ampliada a seis modelos: vivienda de dos plantas ocre, taller bajo/ancho terracota y archivo alto gris salvia, además de los tres marfil iniciales. Plantas, filas de ventanas, cornisas, arcos y puertas adaptados; no se limita a escalar las mallas. Alturas/paletas de muestra siguen editables en el generador.

Visor abre con variantes; B/botón alterna con la muestra inicial conservando cámara/giro/zoom. Cuatro vistas por grupo, ocho PNG revisados y guardados en arte_diseno/riscabruna/fachadas. Importación, render y /comprobar correctos, sin depurador. Se conserva el plano y sigue pendiente construir la ciudad con interiores/colisiones y misiones; no se da por integrada la biblioteca a la aventura. Guía vigente FACHADAS_RISCABRUNA.md.

## Riscabruna: tres fachadas de inspiración romana · 09/12/2026

El creador acepta el plano y autoriza empezar por vivienda, taller y edificio cívico con inspiración romana adaptada a la ciudad caprina minera. Conserva el acabado 3D actual. Muestra independiente Ver_Fachadas_Riscabruna.cmd, sin editor/depurador: materiales mates, piedra cálida/revoque marfil/madera oscura/teja, arcos geométricos, porches y utilería. Guía FACHADAS_RISCABRUNA.md; GLB/escenas en mundo/riscabruna_muestra y fuente Blender/generador originales conservados.

Cuatro capturas reales revisadas y acceso /comprobar correcto; importación y render final sin ERROR/WARNING. Regresiones de movimiento/agua y encargo sin ventana y con perfiles separados. Soportes de cubierta opacos evitan puntos de luz por juntas; colores de texturas corregidos. Visor sin partida JSON. Sin escenas de aventura, project.godot, modelos de personajes, misiones o fuentes canónicas cambiadas; nada publicado a GitHub.

Siguiente paso: revisar fachadas y construir maqueta según el plano aprobado, adaptando huellas, patios y rampas. Las escenas de muestra todavía no son edificios transitables: faltan colisiones, puertas, interiores y servicios, que deben reutilizar los sistemas actuales. No extender automáticamente la biblioteca a toda la ciudad antes de evaluar esa integración.

## Riscabruna: plano espacial 0.1 · 09/12/2026

El creador acepta la visión narrativa 0.2 y solicita avanzar con un plano. Preparados plano general y dos ampliaciones en arte_diseno/riscabruna, con guía PLANO_RISCABRUNA.md y fuente editable JSON/Python/PowerShell. Propuesta de 28 edificios y diez interiores, plazas de carga/oficios y alta, viviendas, rampas y escenas V1–3 para el compañero/La Voz. No se construyó aún en la aventura.

Canteras accesible desde A antes de M7, conexión exterior dibujada fuera de escala mediante transición; el atajo desde Canteras a B comparte el requisito de M7 en ambos sentidos. Gruta conserva requisito de Albor. El jefe atiende en A02 y se traslada a B01, sin duplicarse. Cada mitad continua, pasaje cubierto/fundido entre ambas y sin nombre de destino en el suelo interno.

Composición 2D comprobada sin solapamientos de edificios o calles principales/secundarias sobre sus plantas; tres imágenes revisadas. Medidas orientativas: pruebas de cámara, colisiones y tiempos pendientes de maqueta. Siguiente paso: revisar distribución con el creador y construir volúmenes transitables antes de extender arquitectura. Sin escenas, mecánicas, guardados o Maestro modificados; sin editor/depurador en vivo ni publicación remota.

## Riscabruna: revisión narrativa 0.2 · 09/12/2026

Se conservan gráficos actuales y dirección de ciudad mayor de Salbruma en dos mitades, catorce encargos y apertura de la segunda al entregar el séptimo. Todavía no se modifica la ciudad ni la cadena jugable.

Corrección expresa del creador: el acompañante debe protagonizar las misiones y encarnar reconociblemente a Nehemías. La Voz impulsa al Portavoz a acercarse, alentar y respaldar a ese personaje; deben integrarse frases/pasajes bíblicos en las interacciones. Esto sustituye la propuesta 0.1 de un aprendiz periférico reclutado como premio al final.

PROPUESTA_RISCABRUNA_DOS_DISTRITOS.md, revisión 0.2: maestro de obras caprino que vuelve afectado por el desastre, inspecciona, obtiene respaldo, reúne oficios, dirige la reapertura, auxilia a ambos grupos y confronta daños internos. Catorce encargos con acción propia del compañero, cinco escenas breves de La Voz y cuatro citas breves verificadas de Nehemías, separadas de diálogos originales. La Voz orienta sin revelar anticipadamente las pruebas de Serrabeak; el personaje decide y crece.

Decisión propuesta en 11: respaldar públicamente su reclamo o apartarse para limitarse al encargo. Tras 14 puede ofrecer compañía si se construyó ese respaldo y no se rompió el vínculo atacando al remanente; si no, permanece trabajando en la ciudad. Esta condición concreta sigue para revisión, no está aprobada como canon ni programada. El jefe sigue guiando la cumbre en ambas ramas y el Bardo conserva su vínculo. Nombre, kit/modelo y detalles sociales siguen pendientes.

La distribución espacial, ruta inicial a Canteras, siete identidades originales y objetivos aprobados permanecen en el diseño. Solo documentación: sin scripts, escenas, requisitos activos, premios o guardados cambiados. Antes de implementar hay que revisar escenas y migración de progreso. Las fuentes originales siguen intactas.

## Muestra de acabado animé / cómic · 09/12/2026

El creador autorizó una muestra antes de extender el cambio artístico. Preparado visor independiente Ver_Muestra_Comic.cmd, con Portavoz actual y Pescador aprobado en un pequeño entorno costero de assets locales. Alternancia 1/2 entre materiales originales y sombreado por bandas, sombra azulada, contornos finos y arena clara; misma geometría/cámara/iluminación. Vistas Entorno/Personajes/Rostro, giro y zoom. Guía rectora MUESTRA_COMIC.md.

Diez verificaciones de aislamiento, pintura/textura, esqueletos, cámara y restauración exacta A/B sin fallos. Seis capturas renderizadas fuera de pantalla y revisadas, render final sin ERROR/WARNING, sin editor o depurador visible. Perfil propio sin partida personal. Materiales fuente y anatomía intactos; no se cambian mapas, mecánicas, escenas grandes o project.godot.

Actualización posterior: el creador prefiere el acabado actual y descarta extender la muestra. No aplicar globalmente ni declarar resuelto el parecido del Portavoz por cambiar sombreado. Modelos rechazados siguen provisionales; Riscabruna espera su mapa. Capturas en Codex/MuestraComic20261209/Capturas.


## Asedio corregido y encuentros de Albor · 09/12/2026

Por pedido del creador: básico de Asedio reducido a d4, fijo 0; Aura de Asedio automática al entrar, sin principal/botón/casilla activa, visible bajo el turno. Cargas solo desde cada turno propio; pulso al cerrar la principal. Vara larga y fina diferenciada de maza, proyectiles desde su punta. Compatible con partidas guardadas. Guía y resultados vigentes en ASEDIO_Y_RITMO.md; sustituye la decisión anterior de activación manual.

Sicario y Profeta pasan al motor v2 y arena común con las clases/equipo reales. Perfiles editables y equivalencias provisionales, 16/22 PV y nivel de recompensa anterior; Profeta jefe con límite 15 y EXP incluida en hito. Interacciones de misión priorizadas sobre fauna cercana; recompensas, retirada, retorno y cadena de Albor conservados.

10.000 simulaciones de Asedio con básicos/Descarga: p90 máximo 4 turnos contra iguales y 3 contra inferiores; proporción mínima por caso 99,8 %/98,4 %, cero derrotas. N4, jefes y desgaste no calibrados por esa muestra. Asedio 37 e integración 22, perfiles Albor/seis subclases/vara 32, menú 90 y agarres 137 sin fallos; investigación real completa con retirada y cierre único, más movimiento/agua/encargo. Regresiones y límites en la guía. Sin depurador ni guardado personal. No hay cambios a escenas grandes o anatomía del protagonista. QA-03 persiste al cerrar algunos ensayos.

Riscabruna auditada: conserva terreno, viviendas/rocas y sectores provisionales, distintos del acabado de Junco/Albor. El creador confirmó esperar el mapa antes de reconstruirla; no actualizarla por inferencia. Consulta artística: el 3D puede orientarse a animé/cómic con modelado acorde a referencias, materiales pintados, sombras por bandas y contornos selectivos. Es una dirección a revisar, no autorización para una conversión global ni aprobación de modelos pendientes.


## Pícaro Asesino N1–4 implementado · 08/12/2026

El creador aprobó la revisión 0.2, incluida la corrección de Camuflaje gratuito antes de la principal. Integrado en Nueva partida normal y aventura: dos dagas, insignia N1, mejoras N2/N4, una de cuatro técnicas N2, una de dos pasivas N3, una de cuatro técnicas N4 y atributo N4. I → Habilidades permite elegir y confirmar; guardado conserva variante/equipo/elecciones/PV. Seis opciones de clase/subclase; no se permite cambiar de clase. Guía vigente ASESINO_JUGABLE.md; no se reescribe el Maestro.

Camuflaje no ataca ni pasa turno: permite básico/técnica inmediatamente, una principal, bonus aditivos sobre B. Veneno, Sangrado y Ceguera renovables sin pilas; inmunidades explícitas configurables, sin inmunidades nuevas por inferencia. Estados temporales aislados por encuentro. Arma, atributos y cifras provisionales exportados. HUD/porcentajes, inventario y gestos cortos compartidos; no se cambian modelos o materiales de personajes.

50 verificaciones del kit y 18 de integración sin fallos. Simulación de 44.000 duelos, todas las elecciones N2–4 contra cinco perfiles comunes actuales: muestra completa dentro de cinco acciones para iguales y tres para inferiores. Descarga fuerte: máximo de media 1,51 y p90 de 3 contra iguales; inferiores media 1. Sin límite artificial de turnos; no valida desgaste, jefes o futuros comunes N3/N4. Resultados y límites en la guía. Acceso separado Probar_Picaro_Asesino.cmd; sin depurador ni partida personal tocada.

Pendientes: abanicos/mejoras de Duelista, otras clases, N5+, respec, revisión artística, encuentros históricos de Sicario/Profeta y cierre de Salbruma. Razas siguen pospuestas; no declarar Pícaro o el acto completos. QA-03 conocido continúa abierto.

## Vuelta a clases · Pícaro Duelista · 08/12/2026

El creador prioriza nuevamente las clases; integración de otras naciones pospuesta, sin cambiar su decisión anatómica. Núcleo de Duelista conectado al menú principal, aventura, inventario, armas, HUD y guardado. Parry, Lecturas y dos Guardias documentales; aprobados como ensayo +4 Defensa, principal disponible cada turno, 75 % de básico en cerrada y apertura inicial. Salud 16/+8; números del arma editables. Guía rectora DUELISTA_JUGABLE.md.

Cinco opciones en Nueva partida; Duelista se identifica como núcleo en prueba. No tiene técnicas/pasivas tempranas inventadas, Contrarréplica regalada o Posturas del Guerrero. Habilidades explica pendientes y permite el atributo común N4. KitDeClase/EstiloConHitos comparten elecciones y persistencia con Clérigo, cuyos tipos y partidas se conservan.

Medición final: 30.000 duelos N2/N3, cinco comunes y tres conductas, incluidos Parry/cerrada. Percentil 90 en hasta cinco acciones propias contra iguales y hasta tres contra inferiores; mínimos por caso 97,4 % y 90,1 %. Jefes excluidos, sin límite artificial de turnos. Pendientes cerrar abanicos/mejoras de Duelista, Asesino y los otros núcleos de clase; encuentros legacy y cierre de Salbruma continúan pendientes.

Verificaciones sin depurador: Duelista 34, integración 17, menú/archivo 76, acierto 49, ritmo 27, agarres 111 y regresiones Clérigo/Guerrero sin fallos. Movimiento/agua y encargo histórico completos; menús/importación limpios. Persiste QA-03 en el encargo de ensayo. Sin guardar sobre la partida personal ni publicar a GitHub.

## Razas jugables · Anatomía y muestra Nerakai · 08/12/2026

El creador prioriza integrar las otras razas aprobadas por encima de diseñar clases pendientes. Decisión: Nerakai/Depredadores y Volthyr/Eléctricos conservan cola sin piernas; «Abisales» significa Volthyr/Soberana Abisal, confirmado expresamente. Klaimyr, Vaelith y Venyrix usan adaptación con piernas. Guía rectora RAZAS_JUGABLES.md; los originales no se reescriben.

Primer paso de revisión: muestra independiente Colmillo Abisal, con fuente Blender, rig sin piernas, GLB y visor Ver_Nerakai.cmd. Adaptación provisional pendiente de evaluación artística; no sustituye al protagonista ni aparece todavía como una opción terminada de Nueva partida. Próximo: validar la muestra, resolver agarres/equipo/arena/inventario/guardado y extender a las otras naciones. No inventar aptitudes raciales o clases iniciales por nación.

Verificación: 13 comprobaciones de anatomía, materiales, clips y copia sin fallos; visor/menú importan limpios, movimiento/agua y encargo histórico completos. Sin ventanas, depurador o guardado personal. QA-03 conocido persiste en movimiento. Estudio de unos 135.500 triángulos pendiente de optimización; técnica verificada no equivale a aprobación visual.

## Clérigo Asedio y ritmo transversal · 08/12/2026

Asedio incorporado al selector de Nueva partida y a la aventura, con cetro/escudo, cargas, aura, activas N2/N4, pasivas N3, atributo N4 y guardado compartido. Nombre/temporización de Aura de Asedio y duración de Vulnerable aceptados por el creador; cifras provisionales editables. Guía rectora: ASEDIO_Y_RITMO.md. Muro comparte el kit base, selector y persistencia, sin duplicar esos sistemas.

El criterio del creador aplica a todas las clases: mismo nivel hasta cinco turnos e inferiores uno a tres; jefes según su mecánica. Configuración común RitmoDeCombate, piso de acierto 80/90 % y daño ×1,25/×2 según relación, sin multiplicación acumulativa por niveles. Capitán excluido mediante es_jefe. Muestra final de 80.000 duelos con las cuatro variantes: todas las combinaciones cumplen el objetivo en el percentil 90; cada caso tiene al menos 95,1 % en ≤5 o 93,5 % en ≤3, según categoría. Hay rachas que lo superan. No es un límite artificial de turnos.

Asedio puede probarse con el acceso habitual o Probar_Clerigo_Asedio.cmd, de perfil separado. Pendientes: instructor/alternancia de estilos de Clérigo, respec, N5+, magias/estados definitivos, migración de Sicario y Profeta y el resto del cierre de Salbruma. No declarar todo Clérigo o el acto terminados.

Verificado sin depurador: reglas de Asedio 36, integración 21, ritmo 22, cuatro variantes desde menú 62 y acierto 41 sin fallos; regresiones Muro/Guerrero/Portavoz completas. Movimiento, agua y encargo histórico correctos; importación y menú limpios. Persiste aviso conocido QA-03 al cerrar algunos ensayos. Números, muestras, alcance y pruebas en la guía rectora.

## Acierto de Uscita y selección inicial · 07/12/2026

Pedido posterior del creador: acierto base superior a 79 % contra Uscita para cualquier personaje y elección de clase/subclase en la aventura principal. Incorporado piso editable de 80 % en el perfil de Uscita, mediante bono real y compartido por todas las clases; Guerrero inicial 81,25 % (325/400 combinaciones), sin cambiar daño u otros rivales. Estados negativos siguen teniendo efecto.

Nueva partida abre selección explícita: Guerrero Especialista/Bárbaro o Clérigo Muro, con arma e insignia correctas. La clase queda fija y el Guerrero conserva el aprendizaje posterior de estilos. Cancelar no reemplaza la partida. Pruebas específicas de acierto 33 y tres ingresos a la aventura/guardado 48 sin fallos; mejora del Bardo conservada. Regresiones Muro/Guerrero y movimiento/encargo completas, importación y acceso habitual limpios y sin ventana. Detalles en CLASES_JUGABLES.md. Asedio sigue como próximo bloque; no se implementa otra clase en este ajuste.

## Clases jugables · Clérigo Muro · 07/12/2026

El creador amplía el alcance y confirma Clérigo, primero Muro y después Asedio. Muro incorporado al menú de Nueva partida, con clase fija, vida propia, maza/escudo provisionales, Represalia, activas N2/N4, pasivas N3 y atributo N4. Inventario, HUD, guardado y motor v2 compartidos; partidas antiguas conservan Guerrero. Lanzador Probar_Clerigo_Muro.cmd con perfil separado. Guía rectora: CLASES_JUGABLES.md.

Aprobados primer básico acertado con aturdimiento de una acción (una vez) y siguiente básico tras Represalia +25 %, editables. Ajuste calculado de 40.000 duelos comunes: medias de 1,64–3,43 turnos y al menos 92 % de cada combinación en hasta cinco; los fallos pueden prolongar casos individuales. Jefes según su mecánica, confirmado por el creador. Maza y descarga con números provisionales detallados en la guía. Asedio es el siguiente bloque. Sicario/Profeta siguen históricos, sin adaptación de Muro todavía; no declarar recorrido completo de Clérigo ni cierre del acto.

## Desgarracarnes y ruta pacífica minera · 07/12/2026

Aprobadas ficha editable del Desgarracarnes, secuencia de los siete encargos y evidencia del Nidal previa a la cumbre. Integrados seis Desgarracarnes en Canteras y caza real de cinco, Cámara del remanente, Veta herida y Nidal, tres indicios persistentes, título y tercera dorada. La vía pacífica usa provisionalmente E para despejar el refugio, sin objetos. ENCARGOS_RISCABRUNA.md distingue las pruebas reales de las preparaciones de ensayo.

Quedan pendientes las respuestas sobre comercio del remanente (curativo compra 5/venta 2, stock 2) y defensor caprino (N2, 14 PV, F10, A8, armadura 1, d4). El ataque y el puesto aún no son jugables. El contrato de hostilidad permanente está probado por estado preparado. El título se guarda y reconoce en diálogo; su personalización en UI sigue pendiente. Guía preparado es un estado narrativo; subida, Serrabeak y Tableta siguen pendientes. No declarar cerrado el acto.

## Encargos y rescate minero · 07/12/2026

El creador aprobó tres derrumbes, la primera tanda simultánea de garras/minerales y los premios propuestos. Conectadas ofertas/entregas de los cuatro primeros encargos, recibos de curativos, dos tramos de Galerías y tres obreros auxiliables con guardado. ENCARGOS_RISCABRUNA.md detalla el bloque. La ficha y población de Desgarracarnes esperan respuesta a la propuesta editable; la caza todavía no tiene recorrido real verificado. Las pruebas preparan explícitamente esa entrega para comprobar el rescate. Pendientes secuencia posterior, evidencia previa del Nidal y remanente.

## Evaluación artística del creador · 07/12/2026

El Portavoz mejoró, pero todavía no convence al creador. Por pedido expreso se deja en su estado actual, como adaptación provisional. Los modelos 3D del Bardo, Uscita, Escarión y Klaimyr no alcanzan lo esperado y quedan pendientes de revisión artística futura. Los habitantes de los pueblos recibieron aprobación explícita y son la referencia de calidad lograda. Esta devolución no autoriza otra reconstrucción inmediata de personajes. Los antecedentes de pruebas técnicas no equivalen a aprobación del diseño.

## Manos y rostro del Portavoz · 07/12/2026

El usuario rechazó el agarre y el exceso de relieve de la adaptación. Corregidos centro/orientación de las palmas, dedos/garras, pesos de las escamas y membranas del antebrazo. Rostro suavizado sobre la misma referencia. AJUSTE_AGARRES_PORTAVOZ.md registra fuente, verificación y vista de pose deformada. 85 comprobaciones de Portavoz y 60 de equipo sin fallos. Pendiente aprobación visual del creador jugando.

## Corrección de pintura y salida lateral de Junco · 06/12/2026

Recuperados los colores exportados del Portavoz y activada la pintura de Uscita/Escarión en Godot. Junco incorpora contorno rocoso interior con acceso a Bajíos y ambos muelles. Detalles en CORRECCION_PIGMENTOS_Y_CIERRE_INTERIOR.md. El cierre de Salbruma sigue en Canteras y sus decisiones de misión continúan pendientes.

## Cierre en ejecución · Canteras Escalonadas

El camino minero permite recorrer e inspeccionar tres frentes y volver a Riscabruna. Matriz de contenido, consultas de diseño y guía de prueba en CIERRE_SALBRUMA.md. La primera entrega del jefe espera la definición de cantidad y secuencia.

## Traspaso de cierre del Acto 1 · 06/12/2026

El creador pidió un prompt extenso para continuar con Astra y confirmó el alcance: Salbruma hasta Serrabeak/Tableta y continuación preparada a Zona 2, con Guerrero y sus estilos; sin prólogo ni otras clases. Entregado en PROMPT_ASTRA_CIERRE_ACTO_1.txt, contrastado con Maestro v66, Misiones y Escenarios edición 3, guía ambiental, implementación y decisiones posteriores. El prompt organiza la crisis de Riscabruna, montaña, jefe, ramas, economía pendiente, arte, guardados y criterios de cierre; no declara implementados esos contenidos.

Puntos a resolver durante la implementación: doble salto ya habilitado frente a recompensa de Estribos al final, etapas antiguas de Bajíos frente a costa aceptada, Bardo testigo si no se unió, detalle de remanente/recompensas/fichas/Tableta. Bardo 3D actual sigue provisional; el creador está considerando aportar un modelo hecho. Este pase es documental; no modifica mecánicas, escenas o partida. Al retomar, leer el prompt y el frente específico antes de implementar.

## Rostro del Bardo · 05/12/2026

Devolución posterior: nariz plana y aspecto de plastilina. Refinada la superficie de cara/nariz, pómulos y mandíbula; párpados, cejas, bigote y labios más finos. Aplicado a Bardo normal y musical, con cuerpo y 21 huesos de la fuente conservados por firma/matrices. Referencia aprobada intacta; imágenes de frente/tres cuartos/perfil y fuentes en ENCUENTROS_PREVIOS_BARDO.md. El creador confirmó el camino Junco–Albor para el segundo encuentro. No equivale a aprobación final del parecido.

189 comprobaciones sin fallos, incluyendo 23 de modelos/encuentro preparado y 32 de apariciones tras el refinado; importación sin ERROR/WARNING. Mecánicas, progresión y guardados conservados. Revisiones Blender de fondo y Godot sin ventana, sin depurador ni partida personal modificada. Próximo paso: revisar jugando rostro, hombros y apariciones; música/textos/composición siguen ajustables. Los bloques siguientes conservan antecedentes.

## Apariciones previas del Bardo y hombros · 05/12/2026

Corregidas mangas/canesú del instructor en una copia propia del albatros mostaza, con los originales intactos. Bardo: primera visita a Junco junto al pescador, saludo por proximidad y salida caminando; después, sentado con laúd y tarareo original provisional en arboleda lateral del camino Junco–Albor (ubicación confirmada por el creador, composición de prueba ajustable). Al habilitarse Misterios de la montaña vuelve al encuentro original de Praderas. Una sola identidad, guardado compatible, sin beneficios/reclutamiento temprano ni cambios a misiones. Los encuentros ambientales no bloquean el progreso.

Guía rectora: ENCUENTROS_PREVIOS_BARDO.md. 166 comprobaciones sin fallos (apariciones 32, instructor 34, Riscabruna 100), importación sin ERROR/WARNING y movimiento/encargo completos. QA-03 heredado de cierre en la herramienta histórica del encargo. Godot sin ventana, poses medidas por CPU revisadas en Blender de fondo, sin depurador ni partida personal modificada. Próximo paso: revisión jugando de los hombros y las apariciones; revisar composición del rincón, textos y música provisionales. Los bloques siguientes conservan antecedentes.

## Revisión visual de pueblos · 05/12/2026

Revisados Junco, Albor y Riscabruna. Corregidos los dos instructores antiguos con el albatros animado de chaleco mostaza, reparto provisional autorizado por el creador. Soportes de práctica y ambos tablones con utilería original del estilo costero; tres empalizadas con madera/lona actualizadas. Sin cambios en posiciones, colisiones, misiones, entrenamiento, premios o guardados.

Inventario inicial: 24 habitantes articulados; Profeta y apariciones por misión revisados aparte. Pendientes reales: arquitectura provisional de Riscabruna, sicario genérico del Cayo sin referencia específica y diseños únicos/gestos por oficio/mobiliario final. Informe rector: REVISION_VISUAL_PUEBLOS.md. 107 comprobaciones sin fallos (32 inventario, 34 instructor, 41 pueblos), importación sin ERROR/WARNING y movimiento/encargo completos. Godot solo sin ventana; revisión de fuentes en Blender de fondo, partida personal intacta. Próximo paso propuesto: elegir el diseño del sicario o preparar una muestra arquitectónica de Riscabruna; ninguna de esas tareas queda autorizada automáticamente. Los bloques siguientes conservan antecedentes.

## Arnés protector del Portavoz · 05/12/2026

El creador aprueba sustituir cascos humanos por protección adaptada a cabezas no humanoides. Implementado en el Portavoz un arnés abierto de cuero con guardas acolchadas en sienes, sujeción baja y nuca bajo la cresta. Nombre e icono actualizados; misma ranura Cabeza, +1 Defensa y recompensa de Pesca bajo asedio. ID/archivos históricos `casco_sencillo` conservados para partidas anteriores. No se equipa ni regala otra pieza. Cuerpo, rostro, torso, brazos y cola intactos.

Guía actual: EQUIPO_VISIBLE_PORTAVOZ.md. Configuración `arnes_cabeza` y exportación selectiva --pieza=casco_sencillo. 171 comprobaciones Godot sin fallos, 356 pares en reposo sin cruces y 4 controles anatómicos; importación sin ERROR/WARNING, recorrido/encargo completos sin ventana. QA-03 heredado de audio al cerrar herramientas históricas. Tres renders Blender para revisar frente, rostro y espalda; no captura gráfica nueva de Godot ni depurador. Próximo paso: revisión jugando del arnés con Continuar → I → Equipo. Futuras razas aún requieren adaptación propia; no se declara arte final aprobado. Los bloques siguientes son antecedentes.

## Hombros, pecho y brazos · 05/12/2026

El creador aún ve cruces, localizados en brazos/manos y pecho, y pide hombreras en el torso. Peto con hombreras superiores de cuero, articulación separada, triangulación coherente del espesor, tirante/hebilla apoyados y brazales más cortos sin muñecas/codos. Codos delante del cuerpo y arma/manos desplazados juntos, con margen gradual al alzar. Parámetros editables; orientación y mecánicas conservadas.

El ajuste se limita a pesos y geometría de las prendas y poses visuales de brazos/arma. Fuente nativa y GLB del cuerpo aprobado intactos; copia editable en el conjunto. Reconstrucción: construir_equipo_portavoz.py. Guía y galería: EQUIPO_VISIBLE_PORTAVOZ.md.

113 comprobaciones Godot sin fallos, 358 pares en reposo sin cruces y 3 controles anatómicos. Importación sin ERROR/WARNING y recorrido/encargo completos sin ventanas; QA-03 heredado en herramientas históricas. No se certifica ausencia de toda intersección animada: las poses headless verifican agarres/deformación y el horneado gráfico no está disponible sin servidor gráfico. Próximo paso: revisión jugando del pecho, hombros y muñecas antes de extender el conjunto. Sin depurador ni partida personal modificada. Los bloques siguientes son antecedentes.

## Corrección de superficies del equipo · 05/12/2026

Última devolución: orientación correcta, superficies superpuestas. Corregidos ribetes coplanares, ajuste al cuerpo, espesor de cola y cruces con vendas/tirante/hebilla. Las prendas sustituidas se ocultan al equipar y se restituyen al quitar, independientemente en mundo, retrato y arena. Misma orientación, base/rostro, estadísticas, obtención y guardados. Fuente, cuatro GLB y galería actualizados; parámetros de separación editables.

214 comprobaciones Godot y 361 pares de superficies en reposo sin fallos/cruces; deformación y poses verificadas sin ventana. Importación sin ERROR/WARNING y recorrido/encargo completos; QA-03 heredado en herramientas históricas. Renders Blender inspeccionados, sin abrir editor, juego gráfico o depurador. Detalles y límites en EQUIPO_VISIBLE_PORTAVOZ.md. Próximo paso: revisión jugando con Continuar → I → Equipo antes de extender las piezas. Los bloques siguientes conservan antecedentes.

## Primer conjunto visible · 05/12/2026

El creador autorizó EQ-07. Implementadas apariencias originales provisionales de brazales/cola y torso/casco del conjunto ya obtenible, sin modificar el modelo base, el rostro, estadísticas o recompensas. Se montan sobre los 24 huesos existentes y se actualizan por el mismo EquipoJugador. Retrato vivo y arena con pieles/rig propios; quitar todo deja la ropa base y continuar reconstruye las piezas desde el equipo guardado. Piezas y paleta editables; sin assets externos.

206 comprobaciones sin fallos (equipo visible 52, Portavoz 53, primer conjunto 58, vida/equipo/natación 43), importación sin ERROR/WARNING y movimiento/encargo completos. QA-03 heredado al cerrar herramientas históricas; pruebas nuevas sin avisos. Godot exclusivamente sin ventana; dos renders Blender inspeccionados, sin depurador ni partida personal modificada. Guía actual: EQUIPO_VISIBLE_PORTAVOZ.md. Probar con Jugar_Proyecto_Emblema.cmd → Continuar → I → Equipo. Siguiente paso: revisión jugando de estas piezas; forja/primera receta sigue pendiente de acordar materiales y coste.

## Punto de continuidad · 05/12/2026

El creador considera que el Portavoz mejoró y se acerca bastante, aunque todavía no reproduce lo que busca. Se deja el rostro actual como adaptación provisional y se detiene este pulido para elegir el próximo frente. No equivale a aprobación final del parecido. Recomendación tras revisar los pendientes: vestuario/equipo 3D intercambiable (EQ-07), comenzando por brazales y protector de cola del conjunto ya obtenible. La recomendación aún no autoriza su implementación ni define arte final de armaduras o recetas de forja.

## Portavoz · mirada seria · 05/12/2026

Última devolución: la mirada y los rasgos todavía no se acercaban al diseño. Revisión 4 con seis piezas oculares reconstruidas (almendra estrecha, ámbar y pupila vertical), órbitas adaptadas en la piel, cejas afiladas, mentón compacto y boca más corta/sobria. Mismo rig y parpadeo, cuerpo/armas y mecánicas; fuente y ambos GLB actualizados. Parámetros `expresion_seria` editables. 53 comprobaciones, importación sin ERROR/WARNING y movimiento/encargo completos sin ventana; QA-03 heredado al cerrar el encargo. Comparación antes/después en REFINADO_FAUNA_Y_PORTAVOZ.md, renders Blender en segundo plano. Próximo paso: devolución visual del creador y prueba con Continuar. Los bloques siguientes son antecedentes.

## Portavoz · rostro angular · 05/12/2026

Última devolución: fauna mejorada, rostro del Portavoz todavía redondo. Revisión 3 de su geometría con frente/hocico por planos, mandíbula diagonal y mentón más estrecho, conservando hocico corto, ojos, melena y rig. Configuración `rostro_angular` dentro de acabado_portavoz.json, nativo y ambos GLB actualizados. Los otros modelos no cambian. Comparación antes/después en la galería de REFINADO_FAUNA_Y_PORTAVOZ.md. 50 comprobaciones sin fallos, importación sin ERROR/WARNING, movimiento/agua y encargo completos; QA-03 heredado al cerrar este último. Verificación sin ventanas y renders Blender en segundo plano. Próximo paso: revisión jugando del contorno facial, con Jugar_Proyecto_Emblema.cmd → Continuar.

Actualizado: 2026-12-04. Frente más reciente: Uscita, Escarión y Portavoz por referencia en REFINADO_FAUNA_Y_PORTAVOZ.md. Acceso único con rocas bajas en CIERRE_ACCESO_JUNCO.md. Arena/fachadas/barcas en ARENA_FACHADAS_Y_BARCAS.md. Riberas/Bastión en CONTINUIDAD_RIBERAS_Y_BASTION.md. Pueblos completos en PUEBLOS_Y_COSTA.md. Cámara/interiores de Junco en JUNCO_TRES_ETAPAS.md. Muestra aprobada: JUNCO_ETAPA1_MUESTRA.md. Bastión vigente en BASTION_SIGILO.md; Riscabruna/Gruta/Bardo en RISCABRUNA_Y_BARDO.md. Los bloques anteriores conservan el historial.

## Uscita, Escarión y Portavoz · 04/12/2026

Frente más reciente: REFINADO_FAUNA_Y_PORTAVOZ.md. Los tres modelos usan un acabado revisado desde sus láminas aprobadas: superficies y marcas del Uscita, placas envolventes del Escarión y distribución de color/escamas/indumentaria del Portavoz. Fuentes y GLB actualizados en las rutas ya usadas por la aventura. Hocico corto, proporciones, rig, cámara, colisiones y mecánicas conservados. Otros animales/Klaimyr intactos.

161 comprobaciones de Portavoz/fauna/galería sin fallos; matrices de reposo de 16/17/24 huesos idénticas a los respaldos. Movimiento/agua y encargo Uscita completos; importación sin ERROR/WARNING. QA-03 heredado al cerrar la herramienta histórica del encargo. Verificación final Godot exclusivamente sin ventana y renders Blender en segundo plano, por pedido de no abrir el depurador. Galería y límites en el informe. Datos de prueba separados y partida personal intacta. Abrir Jugar_Proyecto_Emblema.cmd y Continuar; siguiente paso, revisar el parecido y los materiales jugando antes de extender el acabado a otras especies.

## Acceso único y rocas bajas · 04/12/2026

Cerrada la vista exterior de Junco con piedras bajas y un único hueco frente a la línea punteada. El creador autorizó un muro invisible de salto: sigue el contorno y la ribera, no es un piso y la cámara lo ignora. Rocas separadas al menos dos metros de los centros de los troncos; árboles intactos. Se retira la entrada automática por cualquier lado y se conserva el paso con fundido. Guardado en una posición ahora bloqueada se recoloca junto al acceso sin reiniciar progreso. Bifurcación a Marismas situada antes del límite.

96 comprobaciones sin fallos (cierre 30, pueblos 41, barcas 25), con intentos de saltar/nadar por laterales y esquinas. Importación 0 ERROR/0 WARNING; movimiento/agua y Uscita completos. QA-03 heredado solo al cerrar la herramienta histórica del encargo. Tres capturas sin ventanas visibles ni depurador. Sin assets externos, cambios en el pueblo jugable o partida personal modificada. Detalle en CIERRE_ACCESO_JUNCO.md. Abrir Jugar_Proyecto_Emblema.cmd y Continuar; siguiente paso, revisión jugando del tamaño y distribución del borde.

## Arena, límite, fachadas y barcas · 04/12/2026

Arena clara compartida entre Bajíos y Junco, césped disperso cerca del pueblo y creciente hacia el oeste. La vista de regreso usa la decoración real del camino. Rótulo enterrado del ingreso reemplazado por una línea punteada adaptada al suelo. Fachadas/cubiertas completas desde fuera; el corte se reserva al interior ocupado, sin retirar techos de viviendas decorativas por pasar la cámara.

Ambas barcas del muelle de Junco tienen casco abierto, fondo, bancos/bordas/mástil sólidos. Se salta dentro y allí aparece E para Bastión, solo con los pies apoyados y el encargo habilitado. Se reutilizan viaje, advertencia, misión y retornos; no se cambia sigilo, combate o progreso. El ensayo de Bastión inicia a bordo. Sin assets externos, editor/depurador visible o partida personal modificada.

176 comprobaciones sin fallos (barcas/acceso 25, interiores 29, pueblos 41, Bastión 52, continuidad 29); importación 0 ERROR/0 WARNING, movimiento/agua y Uscita completos. QA-03 heredado solo al cerrar las herramientas históricas. Siete capturas reales y guía en ARENA_FACHADAS_Y_BARCAS.md. Abrir Jugar_Proyecto_Emblema.cmd y Continuar; probar saltar desde el muelle a cualquiera de las dos barcas. El siguiente paso es la revisión jugando de estos ajustes.

## Riberas, regreso a Bajíos y Bastión · 04/12/2026

Corregida la contradicción entre vista de acceso continental y pueblo rodeado de agua. Junco tiene tierra continua hasta los muelles y río al este, con la otra ribera visible. Al mirar hacia Bajíos se ve su relieve/sendero y vegetación; Albor prolonga el continente de su ubicación. Arcos retirados con sus colisiones; rótulos de suelo y fundidos conservados. El agua local toma alturas físicas y comparte el acabado lejano.

Bastión actualizado con piedra, losas, torres de esquina, herrajes y embarcadero/barca originales. Se conservan el recinto compacto, cinco coberturas, dos patrullas, detección, jefe/Capitán y retorno. Muelles con rampa y colisión probadas. Es una adaptación gráfica revisable, sin nuevo canon, misiones, premios o assets externos. Geografía 5 y partida personal conservadas.

155 comprobaciones sin fallos (continuidad 29, pueblos 41, aventura/guardados 33, Bastión 52), además de movimiento/cámara/agua y Uscita completos. Importación 0 ERROR/0 WARNING; QA-03 heredado en el cierre de la herramienta de encargo. Ocho capturas reales sin ventanas visibles ni depurador en arte_fuente/continuidad_pueblos/revision. Informe y archivos: CONTINUIDAD_RIBERAS_Y_BASTION.md. Abrir Jugar_Proyecto_Emblema.cmd y Continuar; siguiente paso, revisión jugando de estas correcciones.

## Pueblos completos y costa coherente · 04/12/2026

Nueva regla explícita: pueblos pequeños sin etapas interiores. Alcance elegido: Junco, Albor y exploración costera; Riscabruna queda aparte. Junco une sus tres grupos de composición en un mismo suelo, sin pasos ni rótulos entre llegada/plaza/muelle. Albor conserva su distribución en un recinto completo. Marcos, rótulos de suelo y fundidos solo en accesos exteriores; vistas decorativas desde el camino con la arquitectura real, sin duplicar NPC o interacciones. Retornos separados y barcas de Bastión/Cayo conservados.

Costa con perfil definido, suelo arenoso texturizado, agua suave, árboles/juncos/rocas y acabados originales compartidos con los pueblos. Movimiento, natación, cámara, fauna, secretos y terreno del continente conservados. Planos completos y brújula adaptados. Misiones mantienen sus IDs y premios; la intriga usa los nuevos recintos y el rescate reconoce el volumen actualizado de Junco. Geografía revisión 5 migra posiciones antiguas de ambos pueblos sin reiniciar progreso.

Accesos reutilizan paso_con_fundido y BoteDeViaje; un cruce ocupado por el breve cierre de diálogo queda pendiente hasta poder ejecutarse, sin repetir cancelaciones. Entrada de Albor situada al sur del patio para dejar libre el paso. Pruebas y capturas sin ventanas visibles ni depurador; datos temporales. Abrir Jugar_Proyecto_Emblema.cmd y Continuar. Informe actual: PUEBLOS_Y_COSTA.md; los bloques anteriores de Junco en tres etapas quedan como historia.


Verificación de cierre: 834 comprobaciones sin fallos; movimiento/cámara/agua y Uscita completos, importación 0 ERROR/0 WARNING y lanzador habitual correcto. Nueve capturas reales, con inspección y cámara jugable diferenciadas. QA-03 heredado en el cierre de herramientas históricas. Informe PUEBLOS_Y_COSTA.md.

## Junco y Albor · aventura completa · 04/12/2026

El creador pidió incorporarlos con sus misiones al juego completo. Confirmada la integración existente en Salbruma, abierta por el menú normal; no se crea una segunda cadena ni se copia progreso desde los ensayos. Lanzador habitual: Jugar_Proyecto_Emblema.cmd en la carpeta Emblema, con Nueva/Continuar. Junco conserva siete encargos, etapas, Bastión y retorno; Albor conserva sus siete encargos, Cayo/investigación y requisitos. Las partidas anteriores se adaptan sin reiniciar.

Verificado el lanzador habitual con /comprobar (importación y menú sin errores). Prueba de aventura 33 comprobaciones, matriz de desbloqueos 399 y Bastión 52, todas sin fallos. Primera tanda e investigación completa de Albor terminadas, movimiento/cámara/agua y Uscita completos, salida 0. QA-03 heredado en el cierre de herramientas históricas; sin errores nuevos de compilación.

Nueva prueba de integración por el menú: Nueva sin entregas prefabricadas, primera misión del pescador, guardado parcial, Continuar desde el Junco histórico, acceso a Albor tras siete entregas, interior y recompensas/equipo conservados. La prueba de desbloqueos se actualiza al saludo ambiental aprobado del jefe y al terreno de sus ubicaciones actuales. Instrucciones rectificadas en LEEME.md y LEEME_Accesos_Emblema.txt; los accesos Probar siguen separados del juego habitual. No se modifica la partida personal ni se abren ventanas/depurador.

## Albor · estilo costero e interior · 04/12/2026

El creador eligió Puerto Albor y sus interiores como continuidad del estilo aprobado. Adaptadas cinco viviendas y la taberna con la biblioteca original de paja/entramado; mismo trazado, huellas y posiciones de servicios. Arena compactada con textura original sobre los triángulos físicos existentes; vegetación en bordes, pasto anterior despejado solo dentro del recinto, barcas originales y materiales locales más definidos. Taberna transitable con la albatros, descanso/reposición/guardado conservados, interior a 35° y exterior habitual restituido. El patio del líder mantiene muros, puerta y desbloqueos narrativos. Viviendas decorativas sin ocupantes siguen cerradas.

Perfil visual común a Junco/Albor, resolución definida y ambiente local también en combate; restaura el exterior al salir. Cubiertas de Albor ceden ante la visual de cámara; corte de galerías compartido corregido para nombres con sufijos de Blender. Corregida la creación de rivales de intriga: posición asignada antes de _ready, para que el hogar no sea el origen del mapa. Atributos y secuencia de misiones intactos.

Verificación: 430 comprobaciones sin fallos (Albor 43 + 87 + intriga 104, tienda 36, tabernas 53, Junco 78 e interiores 29), movimiento/cámara/agua y Uscita completos, importación 0 ERROR/0 WARNING y ALBOR_ARRANQUE true. QA-03 heredado solo en cierre de la herramienta histórica de movimiento.

Probar_Puerto_Albor.cmd inicia un ensayo separado, con Junco entregado y Albor por recorrer; no toca la partida habitual. Cuatro capturas reales en arte_fuente/albor_costero/revision, distinguiendo inspección y cámara jugable. Sin paquetes externos, ventanas visibles ni depurador. Próximo paso: devolución jugando antes de extender este acabado al sendero/Cayo/montaña. Informe, edición y archivos en ALBOR_ESTILO_COSTERO.md.

## Junco · cámara habitual e interiores ocupados · 04/12/2026

Retomado el ajuste solicitado tras la prueba: Probar_Puerto_Junco.cmd conserva el encuadre de aventura (−18°/8 m), sin imponer los 55°/13 m de revisión. Taberna, herrería y casa del jefe transitables a pie; jefe dentro con acceso abierto, muros/techo recortables y su progresión anterior. Interior de Junco a 35° configurable, exterior restituido al salir. Suelo de madera en herrería, letrero/chimenea ocultos desde dentro. Saludos ambientales provisionales de jefe/herrero con E, sin nuevos servicios o requisitos de misión. Modelo/fuente original CasaHabitable y herramientas reproducibles, sin assets externos.

El cierre de este frente retoma las comprobaciones y capturas que habían quedado frenadas por un fallo de revisión automática debido al límite de uso, no por un rechazo de seguridad. No se cambian movimiento/cámara compartidos, combate, recompensas o partida personal. Capturas actuales en arte_fuente/junco_interiores/revision; la guía JUNCO_TRES_ETAPAS.md distingue el encuadre nuevo del historial. Siguiente paso: revisión jugando de estos interiores antes de otros pueblos.

Verificación cerrada: 254 comprobaciones sin fallos (interiores 29, tabernas 53, recorrido de Junco 78, muestra 42, Bastión 52), más movimiento/cámara/agua y Uscita completos. Importación final 0 ERROR/0 WARNING; acceso de prueba verifica −18°/8 m. Cuatro capturas reales de cámara jugable inspeccionadas, sin ventanas visibles ni depurador. El saludo del jefe no adelanta Levanta las defensas; su ausencia y regreso tras el rescate siguen funcionando. Albor mantiene su encuadre. Todos los datos de comprobación usan archivos temporales.

## Junco · estilo aprobado integrado en tres etapas · 03/12/2026

El creador aprobó la muestra y dio luz verde, pidiendo separar las vallas de las casas. Corregida la muestra con comprobación de cuerpo/galería/escalera/anexo y aplicada la exclusión a los solares nuevos. Junco ahora tiene llegada, plaza y muelle físicamente aislados, con fundidos bidireccionales reutilizados y sin rótulos de destino internos. Entrada desde Bajíos rotulada PUERTO JUNCO, retorno separado. Misma cámara/movimiento y acabado definido local; se restaura el perfil anterior al salir. Biblioteca original ampliada con taberna/herrería, embarcaderos/barcas, redes y mesas. Albor no se rehace.

Pescador/instructor en llegada; jefe/tablón/taberna/herrero en plaza; guardia, dos defensas, siete Klaimyr de misión, emboscada y barca en muelle. Nodos, claves, siete encargos y premios únicos conservados. Descanso, fauna, posturas y combate compartido siguen funcionando; los duelos de Junco reciben el acabado/ambiente local. El regreso del rescate llega al muelle nuevo y se entrega. Geografía revisión 4 adapta posiciones antiguas de Junco sin reiniciar PV/inventario/progreso ni mover otras zonas. Plano/brújula adaptados; defensas pendientes e investigación marcadas. Probar_Puerto_Junco.cmd ofrece ensayo independiente de la partida habitual.

Verificación: 690 comprobaciones contadas sin fallos (Junco 78, Bastión 52, tabernas 53, desbloqueos 400, reconocimiento 65, muestra 42), más recorrido/movimiento/cámara/agua y Uscita completo. Capturas reales de cada etapa y plano en arte_fuente/junco_tres_etapas/revision; inspección y cámara jugable diferenciadas. Pruebas sin ventanas visibles ni depurador, con archivos temporales. QA-03 continúa en el cierre de herramientas históricas de movimiento/desbloqueos; sin errores en los registros nuevos. Informe, archivos, fuentes y alcance en JUNCO_TRES_ETAPAS.md. Siguiente paso: revisión del pueblo jugando antes de abordar Albor o un perfil gráfico general.

## Junco · muestra gráfica de Etapa 1 · 03/12/2026

El creador aprobó probar primero 3D estilizado más definido, sin pixelado grueso, en una muestra separada. Implementada Junco_Etapa1_Muestra.tscn y Probar_Junco_Etapa1.cmd: arquitectura original de entramado/junco y paja, casa principal con galería y anexo, dos viviendas secundarias, calle arenosa, macizos, árboles, rocas y bordes húmedos. Fuentes Blender y generadores incluidos. Perfil PBR/luz natural/MSAA local y reversible; mantiene movimiento, cámara orbital y Portavoz actuales. Escalera transitable y retirada local de cubiertas reutilizando el encuadre de interior existente.

La muestra desvía el guardado y no carga la aventura habitual. No reemplaza Junco, Albor, sus misiones o transiciones; no modifica project.godot, scripts compartidos, salbruma.tscn o Documento Maestro. Próximo paso: revisar jugando parecido, proporciones, color y densidad. Solo después extender a Etapas 2/3, redistribuir oficios/encargos y evaluar gráficos generales/Albor. La aprobación de esta muestra no equivale a aprobación final de arquitectura, economía o nuevo canon.

Verificación: importación 0 ERROR/0 WARNING; 42 comprobaciones nuevas sin fallos. Regresión: 52 del Bastión sin fallos, movimiento/cámara/agua y misión Uscita completa (ENCARGO_V2_FINAL true), salida 0. Capturas reales de Godot en arte_fuente/junco_muestra/revision; vistas de inspección identificadas aparte de la cámara jugable. Pruebas sin ventanas visibles ni depurador. Render GPU RX 580: medianas 3.41–4.02 ms en cuatro vistas quietas a escala 3D 1, sin prometer FPS. SSAO desactivado solo en la muestra por bloques negros reproducidos en esta configuración; sombras activas. Informe, alcance y archivos: JUNCO_ETAPA1_MUESTRA.md.

## Bastión compacto con sigilo · 03/12/2026

Confirmado e implementado: una incursión, bote directo Junco–Bastión, dos patrullas evitables y coberturas con línea de visión real. Un recinto 52 × 32 m sustituye nueve salas; Caleta/Campamento reservados. Sospecha gradual, cono recortado contra obstáculos y combate v2 al ser descubierto. Bajas/EXP únicas, sin reposición al descansar. Encontrar al jefe activa La última marea, Capitán en el mismo recinto y regreso juntos conservando PV. Siete encargos y premios anteriores; rescate al regresar, última marea en tablón. Ficha/límite del Capitán, habilidades, posturas y emboscada de Junco conservados.

Geografía revisión 3 migra las nueve salas anteriores al desembarco sin mover otra vez costa/Riscabruna. Soldados ya vencidos cuentan como vigías vencidos; rescate entregado no se repite. Guardado tras encontrar al jefe retoma allí el desenlace pendiente. Probar_Bastion_Sigilo.cmd ofrece ensayo jugable con partida separada, sin tocar la habitual. Prefabs de cobertura y puestos/rutas recolocables; informe BASTION_SIGILO.md. Siguiente revisión de este frente: dificultad, visibilidad y composición jugando; el bloque minero permanece pendiente.

Verificación vigente: 791 comprobaciones sin fallos (52 nuevas + 739 de regresión), movimiento/cámara/agua y Uscita completos; arranque del ensayo verificado sin ventanas. Importación 0 ERROR/0 WARNING. Aviso ObjectDB heredado únicamente al cerrar la herramienta de desbloqueos (QA-03), sin errores nuevos. Plano de colisiones/rutas inspeccionado en ../BastionSigilo/Bastion_Compacto_Plano.png; no captura de juego. Sin cambios a partida personal, modelos, fichas, project.godot, Documento Maestro o remoto. Escena grande salbruma.tscn: retirar Caleta anterior y desactivar dos marcadores obligatorios, sin reubicar la costa.

## Riscabruna y Bardo · bloque conservado · 03/12/2026

Implementados: cuatro sectores aislados y transitables de ciudad, siete caprinos por sus referencias aprobadas (jefe/tabernera/herrero/minero/mercader/artesano/aldeana), taberna con descanso, herrería transitable, mapa/brújula y conexión por el Paso. Fondo de Gruta bidireccional a la ciudad tras las siete entregas de Albor, conservando la visita previa necesaria para su encargo. La costa aceptada no se reubica.

Bardo: dos canciones excluyentes con +1 provisional aprobado, editable; E permite elegir fuera del combate, persisten y se aplican en v2/legado y al porcentaje de acierto. Muestra del beneficio y ficha, sin aumentar daño o Agilidad. Se reúne durante el negro de los viajes. Guardados existentes compatibles, sin borrar la partida ni regenerar premios.

Alcance parcial explícito: ciudad/modelos iniciales para revisión, oficios sin nueva economía/forja y siete encargos mineros pendientes de sus escenarios. Llegar constata el objetivo existente de la dorada, sin entregarla ni resolver la cumbre. Próximo bloque: Canteras y primera tanda de Riscabruna, completando antes hábitats/fichas de Desgarracarnes; después Galerías, remanente, Nidal y Cumbre. Praderas/Paso aún requieren su composición definitiva; nombres propios/progresión de canciones siguen abiertos. Informe y fuentes: RISCABRUNA_Y_BARDO.md.

Verificación: 100 comprobaciones nuevas + 824 de regresión, sin fallos; movimiento/cámara/agua y Uscita completos. Importación limpia, pruebas sin ventanas y con archivos temporales. Solo el aviso ObjectDB heredado de captura de movimiento (QA-03); sin errores de scripts/recursos. Modelos reales renderizados en CPU en ../RiscabrunaYBardo/Caprinos_Revision.png; no son capturas de cámara de juego. Se modifica salbruma.tscn únicamente para instanciar la ciudad; sin project.godot, Documento Maestro, partida personal o remoto.

## Historial de frentes anteriores

Dirección aprobada: continuar en este repositorio Godot, conservar exploración 3D pixelada y adaptar los combates a las reglas previamente acordadas. Portavoz al suroeste y rival al noreste en la vista de combate.

Implementado: primera adaptación Especialista/Uscita con arena 3D separada, motor v2, HUD compacto, cuatro casillas, fichas, preparaciones, Guardia, CDs, PV restantes y regreso al sendero. Exploración y encargos del colega conservados.

Provisional: encuadre del fondo contextual y primera adaptación 3D Klaimyr (el encapuchado queda como alternativa); magnitudes de arma/fauna y convenciones de prueba de los datos v2. El arte final y la anatomía no se cierran con esta entrega.

Pendiente: trasladar sicario y profeta con fichas de combate apropiadas; dividir el mapa continuo en etapas aisladas según el diseño; revisión estética y de balance del capitán. El capitán ya usa el motor común con ficha provisional y límite de 15 turnos. El guardado remoto se evaluó en la rama de revisión.

Los combates no migrados conservan la versión legacy. El Documento Maestro no está en este repositorio ni se modificó. No se infieren estadísticas de otras especies ni recompensas.

Informe y verificación: COMBATE_V2_GODOT.md. El antecedente Unity sigue intacto en ../ProyectoEmblema. Rama local, sin publicación remota.

## Ajuste visual posterior del 19/11/2026

HUD agrupado en banda inferior y arena con decorado copiado del lugar real. Nombres compartidos con el mapa; suelo, agua, vegetación y construcciones reutilizados sin duplicar colisiones ni NPC. La exploración conserva su geometría y su cámara se restaura al salir. Ver LAYOUT_Y_ENTORNOS.md.

## Estilo animado y sonido integrado

La distribución del HUD se conserva; marcos pixelados y efectos breves configurables en interfaz/piel_salbruma.tres. Se integró claude 8e86a77 con sonidos provisionales del colega (main no tenía novedades). Reglas v2 y exploración conservadas. Informe: HUD_PIXELADO_Y_ACTUALIZACIONES.md. Todo local, sin push.

## Portavoz Klaimyr · 19/11/2026

El creador autorizó adaptar en 3D las imágenes aprobadas. Primera versión integrada en exploración y combate: cola única, armadura pétrea, aletas cobrizas, telas azul verdosas y tridente visual. Escena modular y parámetros de animación editables; sin cambios de estadísticas ni movimiento físico. El encapuchado anterior se conserva. Ver PORTAVOZ_KLAIMYR_3D.md. Los demás personajes siguen pendientes; no se sustituyeron automáticamente.

## Corrección de paleta del Portavoz

El creador pidió predominio naranja y sus matices. Aplicado a piel, cola, armadura, aletas y telas; reemplaza la paleta gris/verdosa de la primera versión. Forma y mecánicas conservadas.

## Animaciones del Guerrero

El Especialista jugable ya anima sus ataques y preparaciones con lanza de guerra a dos manos, y presenta una Guardia con el asta. El resto del catálogo queda pendiente de contrastar con las fichas vigentes de ataques y armas. Ver COMBATE_V2_GODOT.md.

## Catálogo visual del Guerrero

Documento Maestro v66 y Progresión y Clases v16, consultados en Proyecto_Emblema_Documentacion_Completa_para_Codex (1).zip, confirman Bárbaro con mandoble/hacha y Especialista con lanza/tridente. La escena de ensayo reúne las activas y pasivas descritas hasta nivel 4, las cuatro posturas y la secuencia de insignia de nivel 10. Quedan abiertos los abanicos posteriores a nivel 4 y el detalle de las mejoras intermedias de insignia. Ver COMBATE_V2_GODOT.md.

## Revisión de GitHub · 22/11/2026

La rama local codex/revision-github-2026-11-22 integra 1c506f4, punta de main y claude. Trae el menú principal, guardado, Sendero de los Faros, Puerto Albor, Cayo de Salcristal, su primera tanda de encargos y la investigación. El rediseño remoto se usa en exploración, menús y combates anteriores. El duelo Especialista/Uscita conserva su arena y HUD compacto animado, con su fuente legible a tamaños chicos. El guardado conserva los PV restantes, y los archivos previos conservan su compatibilidad porque el campo PV es opcional.

Los cinco conflictos de Git afectaban el panel y script de combate, el mapa, el trazado y la inicialización del jugador. La interfaz remota de combate se configuró para las especies que siguen en el sistema anterior. Mapa y arena comparten los nombres de los lugares. Se adaptaron las pruebas de Albor, guardado e interfaz para usar su panel y sus rutas temporales en Windows.

Pendiente en el plano remoto: el límite norte recorta el centro del Cayo, algunos objetivos de Albor no tienen marca y la entrega de encargos cumplidos apunta a Junco. Algunas pruebas dejan una advertencia de cuatro objetos sin liberar al cerrar. La rama de trabajo original sigue disponible en su propia carpeta.

## Instructores del Guerrero · 23/11/2026

El cambio de estilo y arma ya se realiza dentro del juego hablando con instructores en Junco y Albor. El estilo activo habilita su familia de armas y la clase está fija en Guerrero. Cambiar de estilo equipa un arma compatible y la partida conserva la selección. La nueva regla del creador reemplaza la variante automática por arma para este frente.

El préstamo gratuito y las figuras de instructor son provisionales. Los valores de armas siguen siendo los de prueba. El Bárbaro tiene Ataque/Guardia y el kit de nivel 2 descrito en la actualización siguiente; los gestos posteriores siguen en el ensayo. Ver LEEME.md para probar el flujo.

## Kit jugable de nivel 2 · 23/11/2026

Se implementaron las dos insignias y las ocho alternativas de Bárbaro/Especialista de nivel 2, incluida Postura Escorpión con Cólera/Maestría, Herida y Sangrado. El instructor equipa una alternativa por estilo, persistente en la partida. El usuario aprobó los valores provisionales de curación, penetración, Sangrado y daño de la apertura del Bárbaro. Las cifras están en kit_guerrero_prueba.tres y las convenciones de activación se explican en LEEME.md.

El kit está conectado al duelo v2 con Uscita. Siguen pendientes Buey y las habilidades de nivel 4, las pasivas de nivel 3, el balance por arma y la migración de los demás encuentros. La elección gratuita en instructor es una herramienta provisional de validación.

Verificación del kit: 36 comprobaciones deterministas nuevas y 32 del motor anterior, sin fallos. El flujo por botones de las ocho alternativas, la Insignia del Bárbaro, el guardado de técnica, HUD, arena, recorrido y encargo del pescador pasaron. Importación sin ERROR/WARNING.

## Fauna de la ruta actual · 23/11/2026

Decisión del creador: completar hasta Puerto Albor y Cayo, sin ampliar hacia Riscabruna/montañas; Escarión y Krabchio neutrales y cazables voluntariamente, con cifras editables. Se consultaron hábitats y referencias del Maestro v66.

Escarión sustituye al lagarto geométrico en Marismas y Sendero (13 individuos); Krabchio adapta pinzas, paleta y cristales asimétricos en el Cayo (6). Ambos usan el motor v2, el kit del Guerrero y perfiles Resource editables independientes. Intenciones, Guardia y embestida cargada reutilizan los estados y la interrupción existentes. Se conservan claves de encargos/guardado y aparición Anómala. No hay premio nuevo.

Los modelos y patrones son propuestas jugables. Desgarracarnes, Profundidades y Serrabeak esperan a sus hábitats futuros; enemigos humanos conservan su sistema anterior. Próximo trabajo de fauna: revisar estos dos modelos y balance con el creador, y luego ampliar los hábitats antes de introducir especies de montaña. Detalles y pruebas en LEEME.md.


## Correcciones de HUD, experiencia y acciones · 23/11/2026

Pedido del creador: sin reintento al ganar; EXP persistente visible explorando/combatiendo y entregando encargos; nombres sin números de habilidad; minimapa circular translúcido arriba a la derecha; inventario con I; unir preparación y ataque para efectos exclusivamente ofensivos.

Implementados los seis ajustes. La progresión usa los porcentajes y reducciones del Maestro v66, excedente y límite 10, y campos opcionales compatibles con partidas existentes (sin otorgar EXP histórica). Comparte guardado y premios entre combate v2 y encuentros anteriores. El inventario presenta pertenencias existentes y el equipo; los instructores y la clase fija se conservan. La brújula reutiliza el trazado y relieve actual. Los refuerzos ofensivos del kit atacan inmediatamente; Escorpión persiste como postura con elección de acción y Guardia de Asta conserva su defensa.

Configuración: reglas_experiencia.tres, kit_guerrero_prueba.tres, nivel objetivo y visibilidad de objetos por Encargo. Las figuras, economía, balance de armas y progresiones de habilidades posteriores al kit actual siguen pendientes. No se amplió el mapa ni se importaron assets. Detalles y pruebas en LEEME.md.


## Vida, equipo, natación y auditoría · 23/11/2026

Implementados: barra de vida de exploración; descanso gratuito cancelable en Junco/Albor; inventario con cabeza/torso/brazos/cola, propiedad real, equipar/quitar, Defensa y persistencia; natación de superficie con animación y salida por orillas. El creador aprobó esas ranuras y el descanso gratuito provisional. La protección inicial se migra; no se otorgaron otras piezas ni se inventaron tiendas, monedas o recetas. La presentación visual del vestuario y las fuentes de adquisición siguen pendientes.

Los encuentros anteriores ahora reciben PV reales, los conservan al ganar y contemplan el equipo por un adaptador de su umbral de acierto. La migración completa a v2 sigue pendiente. El nado no añade buceo/oxígeno ni una penalización inventada, y guardar en el agua conserva la última tierra segura. Se comprobó el cruce Albor–Cayo con colisiones y vuelta a tierra.

Punto de continuación: PENDIENTES_DOCUMENTACION.md. Auditoría de 12 documentos principales/contextuales y 4 referencias técnicas, separando Maestro v66/PC v16 de material sustituido. Próximo bloque explícito: revisar desbloqueo y presentación de misiones, en partida nueva y cargada; ya hay requisitos y no se modificaron en esta entrega. Después, ciclo de adquisición/economía, Guerrero N3/N4 y etapas aisladas, con sus decisiones abiertas.

Verificación de esta entrega: 42 comprobaciones nuevas sin fallos, 47 del HUD previo, 36 del kit, arena, movimiento y encargo Uscita; investigación completa de Albor, incluido el profeta, conservada. Se separaron los descansos de los tablones para no robar la interacción E. Importación sin ERROR/WARNING y capturas revisadas. Las advertencias heredadas de cierre headless permanecen registradas en QA-03.


## Misiones: desbloqueos y presentación · 23/11/2026

Cerrado el bloque aprobado después de vida/equipo/natación. Los requisitos individuales ya existían: se mantuvieron las tandas canónicas y se añadieron grupos reutilizables de siete entregas para desbloqueos regionales. Estado BLOQUEADO derivado, sin cambiar los valores persistidos de misiones iniciadas. Nombres de Junco alineados al Maestro, sin cambiar IDs.

Se corrigió Nueva partida sin archivo para no heredar memoria/avisos de la sesión previa. NPC y tablones priorizan entrega, encargo activo y oferta válida; una misión histórica iniciada sigue accesible aunque falte un requisito anterior. Gruta/bote requieren aceptación. La Voz se anuncia una sola vez cuando se completa el grupo, aunque el último pendiente histórico no sea La última marea. No se borró ni editó la partida del jugador.

Presentación: ! oferta, marca verde entrega, … conversación; diario sin títulos futuros bloqueados. Pruebas: 369 comprobaciones, primera tanda e investigación completa de Albor, movimiento y Uscita; capturas gráficas revisadas e importación limpia. MISIONES_DESBLOQUEOS.md contiene matriz, compatibilidad y configuración. MIS-01/02/03/05/06 cerrados en el prototipo; tercera dorada/montaña, geografía y decisiones narrativas siguen pendientes.

Siguiente frente propuesto, aún sin implementar: fuentes reales de equipo y ciclo de adquisición. Antes de tiendas/forja/consumibles hay que acordar moneda, precios, materiales, recetas y recompensas que la documentación deja abiertos. Guerrero N3/N4 y migración de encuentros v2 siguen como alternativa definida. Ver PENDIENTES_DOCUMENTACION.md.


## Corrección visual del Klaimyr · 23/11/2026

Atendido el defecto de orejas invisibles desde atrás: aletas cefálicas cerradas con canto, bisel, dorso, tres puntas y nervaduras; contorno del cráneo con más segmentos. Referencia aprobada y paleta naranja conservadas. No cambia el pixelado global ni las mecánicas. Escena de arte regenerada y fuente reproducible actualizada; informe en PORTAVOZ_KLAIMYR_3D.md.

Verificados siete ángulos de presentación, exploración y arena v2, 14 comprobaciones del personaje, movimiento/cámara y encargo Uscita. Importación limpia y partida personal intacta. ART-01 continúa parcial: proporciones/acabado general, vestuario y futuro rig aún admiten revisión. El siguiente frente de gameplay sigue siendo adquisición de equipo o Guerrero N3/N4, según decisión del creador; este retoque no inicia esos sistemas.


## Victoria automática y descanso · 23/11/2026

Implementado el pedido: victorias sin botón de confirmación, cierre común para arena v2/encuentros anteriores, enemigo retirado y bajas persistentes hasta el descanso. Las manadas dejan de reponerse por entrar al poblado; descanso confirmado en Junco/Albor cura y repone comunes, incluso con vida completa. No se resucitan rivales únicos de misiones completadas. Se preservan claves de EXP y premios únicos. La derrota no cambia.

Decisión nueva del creador: nombres de insignia **Estocada** (Especialista) y **Tajo descendente** (Bárbaro). Botones, fichas y ensayo actualizados; nombres exportados en KitGuerrero. No hay cambios de efectos ni clase.

38 comprobaciones integradas nuevas sin fallos; 48 de HUD y 36 de kit correctas, movimiento y encargo Uscita verificados. Capturas reales de ambos nombres y descanso en ../CapturasCicloCombateDescanso. Investigación completa de Albor y arena v2 (victoria, retorno, derrota/reintento) también correctas. Importación sin ERROR/WARNING; advertencias heredadas de cierre headless siguen en QA-03. Ver COMBATE_V2_GODOT.md para persistencia/configuración y LEEME para uso. Sin tocar la partida personal, escenas grandes ni project.godot. Próximos frentes de equipo, progresión y mapas siguen pendientes de elección.


## Guerrero nivel 3 · 23/11/2026

Implementado el frente elegido por el creador: cuatro pasivas con efectos reales en v2; elección por estilo en I → Pasivas, validación de nivel 3, confirmación/cancelación, autoguardado, recuperación compatible y aviso de elección pendiente. La clase continúa Guerrero; las pasivas no ocupan casillas activas. No hay sustitución gratuita ni respec nuevo. Valores confirmados: Presión 1 penetración editable; Línea único +1 Ataque sin acumulación.

Reglas y edición en GUERRERO_NIVEL_3.md. Se conservan Furia hasta fallo de básico, Piel una vez por encuentro bajo 50 %, CD de un turno para Presión y consumo del bono de Línea aun si falla el intento. HUD/ficha describen los efectos. Las elecciones de ambos estilos persisten, pero solo la del estilo activo aporta efectos. Partida personal sin modificaciones.

40 comprobaciones de reglas y 25 de interfaz; regresiones del kit, equipo/vida/natación, HUD, arena, movimiento y encargo. Capturas en ../CapturasGuerreroNivel3. Importación limpia; advertencias heredadas de cierre headless siguen en QA-03.

Límite expreso: humanos siguen en legacy y no aplican estas pasivas; se informa en el panel de selección. Siguiente frente recomendado: migrar encuentros humanos a v2 con sus fichas revisables y conservar las condiciones narrativas, antes de extender N4. Equipo/economía y etapas aisladas siguen pendientes. No se modificaron documentos maestros, escenas grandes ni project.godot.


## Pasada gráfica general · 23/11/2026

Atendido el pedido de mejorar los gráficos conservando 3D pixelado y Salbruma costera. Más definición por defecto (360 de alto interno; arena píxel 2), cuatro bandas de luz, ambiente/sol y contacto por SSAO moderado, suelo de variación más limpia, materiales originales de madera/teja/revoque, vegetación menos moteada y agua con crestas coherentes. Corregida la espuma blanca fuera del mapa finito detrás del Cayo. No se rediseña al Klaimyr ni se importan assets.

Seis vistas reales comparadas, medición local orientativa y ejecución gráfica sin errores. Movimiento/cámara/colisiones, encargo de siete Uscita, arena/retorno/derrota y 42 comprobaciones de equipo/vida/natación verificadas. Importación y lanzador limpios; QA-03 conserva la advertencia heredada de cierre headless. Detalles y controles en MEJORA_GRAFICA_SALBRUMA.md; capturas en ../CapturasGraficosAntes y ../CapturasGraficosDespues.

Escena grande mundo/salbruma/salbruma.tscn: solo cambios de entorno, luz y colores. Sin cambios a project.godot, geometría física, tamaños, progresión o partida personal. Los modelos definitivos y la distribución final siguen en ART-01/02/05. Próximos frentes de gameplay (humanos v2, equipo, N4 y etapas) continúan pendientes de elección; esta pasada no los inicia.

## Variantes Klaimyr · preparación de modelos

Atendido el pedido de trabajar los otros modelos definidos: cuatro primeras adaptaciones 3D de Bastiones, diseño 1 principal y 4 alternativo, masculinas y femeninas. Cola única, placas y aletas cerradas, paleta mineral/cobriza coherente; Portavoz naranja intacto. Escenas independientes en personajes/modelos/klaimyr, contrato de animación compartido con FiguraKlaimyr, galería giratoria y Ver_Modelos_Klaimyr.cmd. Referencia del creador archivada, sin assets externos.

Importación sin ERROR/WARNING; 42 comprobaciones de variantes y 14 del Portavoz sin fallos. Movimiento, encargo de siete Uscita y lanzador verificados. Capturas reales en ../CapturasVariantesKlaimyr. Informe y edición en MODELOS_KLAIMYR_VARIANTES.md.

Alcance: modelos preparados para revisión, no asignados a personajes de campaña. Queda abierta la prioridad consultada entre asaltantes/capitán y variantes; no se inventa correspondencia de diseño con rol. El concepto y GLB del capitán del colega siguen siendo propuestas sin aprobación confirmada. No se tocaron NPC, estadísticas, misiones, guardado, escenas grandes ni project.godot. La migración humana v2, N4, equipo y etapas aisladas siguen pendientes.

## Klaimyr · revisión de anatomía del 24/11/2026

El creador rechazó la primera tanda: variantes prácticamente iguales, aspecto general alejado de las referencias y lectura de piernas más cola. Esa tanda no está aprobada. Se reconstruyeron los cuatro Bastiones con cuerpo alargado, menor cabeza pétrea, cráneo barrido, brazos continuos, placas curvadas y una sola unión caudal, sin formas pares inferiores. Principal masculino con placas dorsales y femenino con coral; alternativas con membranas de distinta envergadura/altura.

Galería ampliada: 1–4 aislar, 0 conjunto, V vistas, S siluetas y P definición del juego; inicia sin pixelado para revisar anatomía. Perfiles Resource ajustables y regenerador propio. 54 comprobaciones de geometría, conectividad, cierre y animación sin fallos; se revisaron también las vistas reales y el Portavoz existente sin modificarlo. Capturas en ../CapturasKlaimyrRevision2. Informe: MODELOS_KLAIMYR_VARIANTES.md.

La nueva adaptación sigue pendiente de revisión visual del creador. No se asignaron figuras a NPC ni se alteraron combate, cuerpos físicos, escenas de campaña, guardado o project.godot. Los demás pendientes de gameplay conservan su estado. No sustituir la revisión visual por una prueba de nombres de nodos.

## Klaimyr · rechazo de las dos tandas y corrección de referencia

El creador rechazó también la revisión 2 y autorizó cambiar a un único modelo orgánico, empezando por rostro/anatomía/silueta. Durante la inspección de herramientas aclaró que las imágenes tomadas como base no son sus diseños correctos. Esa corrección prevalece sobre la selección deducida de Bastiones.png y de la Biblia Visual para este pedido. No modelar a partir de esas imágenes ni del concepto del capitán como alternativa.

Blender 5.2.2 LTS está instalado y se pudo abrir el GLB existente, pero se detuvo la inspección al recibir la corrección. No se creó un modelo nuevo ni se alteró la campaña. Se pidió al creador la ruta/nombre de los archivos correctos; esa identificación es necesaria antes de continuar el frente. Las dos tandas anteriores quedan descartadas y se conservan únicamente como antecedentes. No eliminar ni modificar las referencias originales o el Documento Maestro.

## Klaimyr · referencia correcta recibida y bandido 12

Recibido Emblema_Imagenes_Desde_2026-10-05_Completo.zip (79 originales, con variantes históricas). El creador eligió expresamente **12 · Bandido robusto de manos vacías**. Su anatomía es bípeda con cola; la frase anterior “todos tienen piernas además de colas” describía el diseño y se había interpretado erróneamente como un defecto. Se rectifica esa interpretación. La referencia 12 y su procedencia/hash se conservan junto al estudio; el resto del ZIP no queda aprobado automáticamente.

Nueva pieza en Blender 5.2.2: piel fusionada, volumen abdominal, hocico corto, órbitas/narinas, manos/garras, dos piernas y cola posterior con aleta; indumentaria separada. Archivo nativo editable, exportación GLB y visor independiente con frente/perfil/espalda/rostro, arcilla, siluetas y ocultación de equipo. Ver_Modelos_Klaimyr.cmd abre el estudio vigente; Abrir_Bandido_en_Blender.cmd abre el nativo. Informe: BANDIDO_ROBUSTO_ESTUDIO.md.

Estado: estudio de anatomía/silueta pendiente de revisión visual, no modelo final aprobado. Faltan acabado de escamas, retopología/UV, rig y animación antes de integrarlo en un personaje. No se cambiaron protagonista, NPC, mecánicas, guardado o escenas de campaña. Los antecedentes Bastiones siguen descartados. Siguiente acción: revisar esta única pieza con el creador antes de derivar variantes o animar.

Verificación del estudio: 15 comprobaciones de importación/geometría/materiales/visor sin fallos; importación sin ERROR/WARNING, movimiento y encargo Uscita correctos, lanzador probado. Renders del .blend y capturas Godot revisados. La selección de la referencia está confirmada; la aprobación visual de esta malla sigue pendiente.

## Bandido robusto · refinado de rostro

El creador valoró la base como más cercana a su idea y pidió seguir refinándola; eligió explícitamente priorizar el rostro. Se conserva la dirección corporal de la referencia 12 y se trabaja hocico/mandíbula con planos redondeados, boca cerrada esculpida en la piel sin labio tubular, párpados/pómulos, narinas laterales y escamas faciales de bajo relieve. Las crestas tienen más barrido y acabado mate. No se generan variantes ni se anima todavía.

Archivo nativo y GLB actualizados; el mismo visor abre esta pasada. Los renders y comparación se guardan en ../EstudioBandidoRobusto_RefinadoRostro y las capturas Godot en ../CapturasBandidoRostroRefinado, conservando las imágenes previas. La aprobación visual final sigue pendiente, así como retopología/UV y rig. Sin cambios en campaña, mecánicas o guardado.

Verificación del refinado: 15 comprobaciones del visor sin fallos, importación Godot sin ERROR/WARNING, movimiento y encargo correctos; renders de rostro en color y arcilla y comparación con la cámara anterior revisados. La malla continúa pendiente de aprobación visual.

## Klaimyr · catálogo y Portavoz por sus diseños

El creador aprobó visualmente el refinado del robusto 12 y pidió trabajar los otros Klaimyr y el Portavoz, conservando identidades específicas de cada imagen. Doce estudios nuevos (once bandidos y el Portavoz), más el robusto aprobado, en un catálogo de trece entradas. Anatomías atléticas/esbeltas/femeninas/corpulentas, rostros, crestas, colas, vestuario y armas por referencia; no un único cuerpo recoloreado. Las variantes 4/12 comparten el diseño corporal de sus imágenes.

El Portavoz usa la referencia T frontal correcta, con piernas y cola, naranja, corona, tirante y vendas; sin arma incrustada para conservar las armas funcionales por estilo. Fuentes .blend y perfiles JSON por pieza, GLB y visor con selector, imagen original y apertura en Blender. Ver_Modelos_Klaimyr.cmd abre el catálogo. Informe: CATALOGO_KLAIMYR_3D.md.

Los archivos del robusto aprobado se conservan. Las adaptaciones nuevas requieren revisión visual; son estudios sin retopología/UV finales, rig o animaciones, todavía sin sustitución en la campaña. No se introdujo selección de clase/raza ni se tocaron movimiento, cámara, combate, guardado o escenas de mundo. Próximo paso: revisar cada pieza y preparar el rig antes de integrarlas funcionalmente.

Verificación: catálogo 109/109 y visor original 15/15; importación sin ERROR/WARNING, movimiento, encargo Uscita y lanzador correctos. Treinta y nueve capturas y láminas de comparación en ../CapturasCatalogoKlaimyr. Hashes del .blend y GLB del robusto aprobado idénticos a HEAD anterior.

Corrección posterior solicitada: cara del Portavoz y del Jefe gris más estrecha. Tras pedir una reducción mayor, los factores faciales quedan en 0.70/0.68 respecto de las piezas iniciales (−30 %/−32 %), independientes de cuerpo y equipo. Solo esas dos fuentes/GLB se actualizan. Detalles y verificación en CATALOGO_KLAIMYR_3D.md; comparación en ../AjusteRostrosKlaimyr. Sigue pendiente el rig para integrar funcionalmente estos estudios.

Verificación de esta corrección: catálogo 109/109, importación limpia, movimiento y encargo correctos; comparación geométrica y visual confirma el ajuste localizado. Sin cambios en los demás modelos ni en la campaña.

Última indicación: el hocico seguía ancho; usar el Portavoz activo en el juego como referencia. Se identifica la escena funcional jugador/modelos/portavoz_klaimyr.tscn y se captura su rostro. Se conserva el ancho de cráneo corregido y se afina localmente nariz/mandíbula con ancho_hocico 0.68 en ambos perfiles. El modelo funcional permanece intacto. Ver CATALOGO_KLAIMYR_3D.md.

Remate final reimportado sin ERROR/WARNING, catálogo 109/109 y geometría localizada comprobada. Comparaciones actualizadas en ../AjusteRostrosKlaimyr/comparacion_hocicos.jpg y comparacion_rostros.jpg. Fuentes nativas y GLB sincronizados.

## Portavoz · definición contra la referencia frontal

Pedido siguiente: comparar el diseño del Portavoz con el modelo Blender y definirlo más. Acabado propio solo del Portavoz: mejillas/mandíbula menos redondas, ojos más oblicuos, corona laminar radial en dos capas, más de 1100 escamas con relieve controlado, naranja sin manchas de camuflaje, regiones oscuras en hombros/rodillas, paño dividido, aros y vendas. Nativo y GLB actualizados; otros doce modelos y campaña conservados. Informe rector: REFINADO_PORTAVOZ.md; vistas del nativo y comparación en ../RefinadoPortavoz. Continúa sin rig/UV finales y pendiente de revisión visual, sin sustitución funcional.

Verificación: cinco renders nativos revisados, construcción/render salida 0; importación final sin ERROR/WARNING y catálogo 109/109. Movimiento/encargo correctos durante el refinado. Comparación de diseño y rostro, capturas Godot y láminas actualizadas. Siguiente paso: revisión visual del creador antes de preparar rig o extender el acabado a otros diseños.

La comparación final incorpora además la membrana dentada de la corona ilustrada, con borde/nervaduras oscuros y dos capas de placas interiores; no solo puntas separadas. Colores de membrana y borde editables en el perfil.

## Portavoz · sustitución predeterminada autorizada

El creador valoró la mejora y pidió más altura, rostro triangular y melena hacia abajo, y reemplazar el modelo por defecto para probarlo. Aplicado al perfil/Blender; exportación estática y jugable separadas. Rig inicial de 24 huesos y pesos editables; FiguraPortavoz conserva el contrato FiguraKlaimyr y sigue las empuñaduras de ArmaDelGuerrero con IK. Piernas, cola, nado, saltos y copia de combate animados. Mismo punto de entrada portavoz_klaimyr.tscn, escena anterior archivada; sin cambios de colisión, reglas, clase, guardado o escenarios.

Estado operativo: el acceso habitual Jugar_Proyecto_Emblema.cmd carga el protagonista nuevo al Continuar. Informe rector PORTAVOZ_JUGABLE.md. Sigue como integración de prueba; pendientes pulido de pesos/dedos, retopología y UV finales. Siguiente paso: prueba del creador con la cámara de exploración y las cuatro armas, sin migrar todavía los otros diseños.

Verificación: protagonista/armas 50/50, ciclo de combate/descanso 38/38, catálogo 109/109; movimiento y encargo Uscita correctos. Importación sin ERROR/WARNING y lanzador habitual comprobado, salida 0. Capturas en ../PortavozJugable. La prueba de retorno añade diagnóstico de posiciones tras una primera diferencia no reproducida; repetición con distancia 0 en los tres encuentros, sin alterar lógica de juego.


## Junco · revisión de jugabilidad y primeros habitantes · 24/11/2026

Pedido actual atendido: marcha por apoyo/recuperación con IK y planta estable; Guardia Klaimyr junto al muelle y Pescador Uscita en la posición anterior del guardia; diario con entregas/ofertas habilitadas y aviso de siguiente tanda. Los ocho asaltantes ya aparecían en Caleta: se comprobó su generación, se aclaró el rumbo en encargo/brújula y se redujo el pasto alto en ese claro. Las bajas siguen ausentes hasta descansar.

Albor exige ahora las siete entregas de Junco mediante un acceso reutilizable por CadenaDeEncargos. Barricada visible provisional, colisión de la huella completa y entrada exterior para una carga histórica dentro del recinto. No elimina avances ni misiones históricas; no divide etapas.

Decisión nueva explícita del creador: alternar estilos aprendidos desde el inventario. I → Armas muestra las cuatro armas de práctica, equipada/disponible/bloqueada. Antes de cambiar hay que aprender el estilo y confirmar una técnica con el instructor; cancelar no enseña/equipa. Técnicas y pasivas propias al alternar, clase fija Guerrero. Campos opcionales de aprendizajes/confirmaciones en el guardado; partidas anteriores conservan su arma y deben confirmar técnica una vez antes de cambiar, sin inventar historial de aprendizajes.

Descripciones al pasar el mouse en instructor/pasivas y porcentaje de acierto en ataque/técnicas ofensivas, con modificadores compartidos con la resolución v2 y sin consumir RNG/estados. Legacy muestra su porcentaje real de umbral/certero; todavía no migra humanos a v2.

Habitantes iniciados según las referencias del ZIP correcto: pescador con sombrero/caña (variante elegida por el creador), jefe pesquero de abrigo azul y tabernera de falda terracota/delantal. Tres fuentes Blender editables, GLB y procedencia con hashes. Primeras adaptaciones integradas para revisión, sin dar por aprobado el parecido 3D ni importar recursos externos. Guardia y otros habitantes aún conservan sus marcadores.

Informe rector REVISION_JUGABILIDAD_JUNCO.md. Verificación: revisión integrada 77, porcentaje 11, kit 36, pasivas 40, interfaz N3 25, desbloqueos 369, Portavoz 50, ciclo/descanso 39 y vida/equipo/nado 43, sin fallos; instructores y ocho técnicas por botones correctos. Movimiento/cámara/agua y encargo Uscita en GPU; importación limpia y lanzador comprobado. Algunas herramientas headless conservan cuatro ObjectDB heredados al cerrar. Capturas y logs en ../RevisionJugabilidad. Partida personal intacta y trabajo local, sin push.

Siguiente paso: revisión del creador de marcha y las tres adaptaciones de habitantes en el juego. Siguen pendientes migración de humanos al combate v2, rig/animación particular de otros Klaimyr, habitantes restantes, economía y etapas aisladas; no se incorporaron por inferencia en este bloque.


## Entorno · árboles y pueblos refinados · 24/11/2026

Pedido del creador atendido sobre los modelos disponibles: árbol compartido con tres siluetas, tronco curvo/raíces/ramas y copas irregulares; catorce casas de Junco/Albor con hastiales, entramados, aleros, contraventanas y relieve de tejas; dos puestos con lona y detalles de carga. Geometría original agrupada por material, mallas de árbol compartidas, viento/tintes/ventana de follaje conservados.

Guía de Escenarios recibida: pueblos civiles y costeros, Junco pesquero sencillo y Albor algo más comercial. La arquitectura definitiva permanece abierta: el refinado es una propuesta del prototipo, sin especies ni símbolos nuevos fijados como canon. No cambia distribución, escala física, servicios, NPC, rutas, accesos, misiones, combate o cámara. Las escenas grandes salbruma.tscn/terreno_de_prueba.tscn y project.godot no se modifican.

Informe rector **REFINADO_ARBOLES_Y_PUEBLOS.md**. Inspector: silueta por árbol; refinar_construcciones, detalle_tejas y Reconstruir visuales en Elementos. Sigue siendo geometría procedural editable desde sus generadores, sin assets externos.

Verificación: 296 formas físicas iguales al estado anterior y 205 árboles con posición/giro/escala idénticos; 19 comprobaciones de mallas y 77 de jugabilidad sin fallos; fondos de combate correctos. Diez vistas GPU comparables y lámina de variantes, movimiento/cámara/agua y encargo de siete Uscita con entrega correctos; importación sin ERROR/WARNING y lanzador habitual comprobado. Algunas herramientas headless conservan cuatro ObjectDB heredados al cerrar. Comparaciones/logs en ../RefinadoEntorno. Partida personal intacta; trabajo local, sin push.

Siguiente paso: revisión del creador del acabado de árboles, Junco y Albor en el juego. La arquitectura final, habitantes restantes, modelos enemigos/rigs, migración de combate y etapas aisladas mantienen sus pendientes; este pedido no amplía esos frentes.

## Tabernas reconocibles y descanso interior · 24/11/2026

Pedido actual: servicios reconocibles entre aldeas, comenzando por una taberna real atendida. Decisión explícita: tabernera albatros en Junco y Albor por ahora; la cabra sigue reservada para Riscabruna. Se convierten dos casas existentes, con sus plantas/alturas, en edificios transitables. Cartel común de jarra/cama, toldillo y luz; acabados locales conservados, puerta de Albor orientada hacia la calle.

Entrada/salida caminando por puerta física y rampa con rellano, sin salto, carga ni teletransporte. Interior con mostrador, tabernera, mesa/bancos, barriles y camastro. Cubierta/fachada se retiran al entrar, muros bajos visibles y paredes físicas activas. Cámara interior inclinada sin invertir el giro ni los controles; exterior restaurado al salir. El pasto se excluye de las dos huellas conservando el muestreo exterior.

TabernaCostera hereda PuntoDeDescanso: descanso gratuito, confirmación, curación y reposición común existentes; cancelación sin efecto. Guardado interior compatible y personal intacto durante las pruebas. Prefab y recurso IdentidadTaberna reutilizables, con parámetros de Inspector; jerarquías generadas claras. Salbruma usa los mismos nombres DescansoJunco/Albor; el banco genérico se conserva para otros prototipos. No se añadieron tienda, economía, misiones, arte externo ni cambios al Documento Maestro.

Informe rector **TABERNAS_Y_SERVICIOS.md**, capturas/registros en ../Tabernas. Verificación funcional: 53 comprobaciones de ambas tabernas, 39 de ciclo combate/descanso, 43 de vida/equipo/nado y 77 de revisión integrada, sin fallos. Las dos herramientas anteriores headless de descanso conservan la advertencia heredada de cuatro ObjectDB al cerrar; la prueba nueva de tabernas no la presenta.

Movimiento/cámara/agua y encargo Uscita con siete victorias/entrega completos en GPU. Importación sin ERROR/WARNING y lanzador `/comprobar` correcto. Rama local, sin push.

Siguiente paso: revisión del creador de la arquitectura e interiores en el juego. La tabernera específica de Albor y los demás servicios/habitantes siguen pendientes; no se fijan diseños ni mecánicas nuevos por inferencia. Arquitectura y mobiliario actuales son propuesta provisional editable.

## Agua por proximidad y Klaimyr accesibles · 28/11/2026

Retomado y completado el último pedido: las olas dejan de ser un fondo constante. Controlador único junto al jugador real, máximo −32 dB frente a −14 anterior, fundido por distancia entre 2 y 18 m, pausa lejos del agua, viento a −24 dB, atenuación interior y silencio al regresar al menú. Se consulta relieve inundado real, incluyendo arroyos y agua bajo puentes; recurso PerfilDeAmbiente editable. WAV y efectos existentes conservados.

Los ocho asaltantes están en Caleta, al norte de Junco. Corregido el bloqueo a nivel 2: faltaba zona manual y su agresión automática solo alcanza protagonistas de nivel 1. Ahora **E → Enfrentar Klaimyr** reutiliza el combate existente, sin cambiar nivel ni regla de agresión. Se mantienen baja, avance único, guardado/continuación y reposición al descansar. Emboscada/Última Marea reutilizan la zona heredada. Las indicaciones de Caleta/encargo explican E y el descanso.

Informe rector **AUDIO_Y_KLAIMYR.md**. Prueba integrada GPU **54/54**, incluidos niveles de mezcla, cámara independiente, interior, menú, ocho apariciones, encuentro con E a nivel 2, victoria, avance, continuar, descanso y agresión original a nivel 1. Movimiento/cámara/agua y encargo de siete Uscita con entrega completos en GPU; importación limpia y lanzador comprobado. Registros/capturas en ../AudioYCaleta. Partida personal intacta; sin push, assets externos ni cambios de escenas grandes.

Siguiente paso: prueba del creador del volumen percibido y la ruta a Caleta. Los Klaimyr enemigos todavía muestran las figuras provisionales; la incorporación/rig de los estudios nuevos y su migración de combate siguen pendientes, no se dieron por implementadas en esta corrección.

## Bandido robusto jugable y revisión de misiones · 29/11/2026

Pedido autorizado: comenzar un enemigo completo con el robusto 12 aprobado y revisar las misiones activas/desbloqueos. Asaltantes comunes de Caleta y emboscada ahora instancian una copia jugable del estudio, con 24 huesos, pesos editables, marcha con IK/apoyo, respiración/cola, golpe sin arma, guardia, reacción y derrota articulados. Se conservan forma/color aprobados; fuente/GLB estáticos con hashes idénticos. No se replica el Portavoz ni se asigna un arma a un diseño de manos vacías.

Protocolo visual opcional entre CriaturaDePrueba, gestos y encuentro anterior: cápsula, detección, estadísticas, daño, misiones, bajas y guardado sin cambios. El capitán conserva su marcador propio y las otras variantes siguen separadas. No se migran todavía encuentros humanos al motor v2. Copia nativa/GLB/escena/generador reproducible; sin assets externos ni cambios de escenas grandes.

Auditoría de 16 misiones: partida personal leída, sin escribirla. Pesca bajo asedio activa 0/7; Mermar sus filas disponible con el guardia; catorce bloqueadas. Tandas/requisitos coherentes con Maestro v66 y las siete entregas previas de Junco para Albor. Sin misiones históricas adelantadas en esta lectura. No se cambiaron requisitos, avances ni recompensas. Los objetivos/cantidades aún abiertos del documento mantienen los valores provisionales anteriores.

Informes rectores **BANDIDO_ROBUSTO_JUGABLE.md** y **REVISION_MISIONES_SALBRUMA.md**. Capturas/registros en ../BandidoJugable. Sigue siendo una integración visual para prueba: retopología/UV finales, pulido de pesos y aprobación del movimiento pendientes. Siguiente paso: revisión del creador del robusto en Caleta; luego otras variantes/rigs y fichas humanas v2, con decisiones pendientes consultadas antes de fijar valores.

Verificado: robusto GPU 27, Caleta/audio GPU 54, desbloqueos 369, Portavoz/armas 50 y ciclo combate/descanso 39, sin fallos. Movimiento/cámara/agua y siete Uscita/entrega completos en GPU; importación limpia y lanzador comprobado. Inspección visual corrige estiramientos de torso, escala de piel y caída; geometría deformada con altura de presentación ~1,87 m. Advertencia heredada de cuatro ObjectDB al cerrar algunas herramientas headless anteriores documentada. Trabajo local, sin push.

## Progresión comunicada y población costera · 29/11/2026

Las entregas de Junco y Albor notifican automáticamente las siguientes ofertas, con habitante de contacto; el diario incluye ambas regiones según su progreso y oculta lo bloqueado. Catálogo de cadenas editable compartido, sin cambiar requisitos/recompensas ni aceptar encargos por el jugador. Continuar no repite las notificaciones.

Cinco adaptaciones nuevas de láminas aprobadas: líder de Albor, anciano, vestido salvia, civil gris y chaleco mostaza. Reparto civil provisional por rol/vestimenta autorizado por el creador. Figuras estáticas; se conservan interacciones y colisiones. Jefe rescatado/acompañante reutilizan su diseño anterior. Fauna de la ruta con nuevas figuras articuladas Uscita, Escarión y Krabchio; mismos encuentros, manadas, recompensas y descanso. Desgarracarnes preparado como estudio separado; no se inventa hábitat ni ficha en la costa.

La revisión detectó que la barrera de admisión se tomaba como piso y elevaba vecinos de Albor al iniciar cerrado. Se excluye ese volumen de las consultas Suelo, conservando su colisión y requisitos. Fuentes Blender/GLB, referencias exactas y procedencia incluidas; ningún asset externo. Las mallas nuevas esperan revisión, no se declaran aprobadas por tener referencia aprobada.

Informe rector: **POBLACION_Y_PROGRESION_SALBRUMA.md**. Capturas/registros en ../PoblacionYFauna. Próximo paso: probar el desbloqueo desde las dos primeras entregas y revisar figuras en sus hábitats; luego pulir/animar habitantes y seguir con otros personajes según su diseño. Continúan pendientes capitán/variantes, economía y fauna de escenarios posteriores. Trabajo local sin push; salbruma.tscn contiene nuevas asignaciones visuales, sin alterar dimensiones o cámara del mapa.

Verificación de esta tanda: 115/115 nuevas, 369/369 desbloqueos y 77/77 jugabilidad. Fauna integrada y primera tanda de Albor (viaje, guardado/continuación, cinco caparazones, arena, gruta y entregas) sin fallos; investigación de Albor comprobada. Movimiento/cámara/agua y encargo Uscita con ocho combates y entrega en GPU, sin errores. Importación limpia y lanzador correcto. Advertencia heredada de cuatro ObjectDB al cerrar algunas herramientas headless anteriores. Fuentes y referencias de los nueve estudios comprobadas; sin modificar modelos aprobados anteriores ni publicar a GitHub.

## Habitantes articulados · 29/11/2026

Continuación pedida por el creador: ocho copias con rig de 21 huesos, pesos editables y animador procedural compartido. Respiración, mirada suave y parpadeo en reposo; piernas/pies con IK cuando el jefe se desplaza durante rescate o acompañamiento. No cambia sus rutas, condiciones narrativas, colisiones, interacciones o servicios. Pausa/ocultación detienen gestos, y el testigo tendido queda quieto. Caña/manos y bajos de prendas tienen asignaciones propias; fuentes estáticas y geometría de reposo conservadas.

Informe rector **HABITANTES_ANIMADOS.md**. La escena grande salbruma.tscn solo cambia referencias visuales, junto con las figuras de IntrigaAlbor y el prefab de taberna. Sin cambios en project.godot, Documento Maestro o partida personal. Parámetros editables en las ocho escenas de habitantes/animados. Capturas y muestras GIF en ../HabitantesAnimados; no son rutinas de paseo nuevas.

Verificado: 63/63 de figuras/integración y 53/53 de tabernas, investigación completa de Albor, movimiento/cámara/agua y encargo Uscita con ocho combates/entrega, sin fallos. Muestras gráficas 48/48. Importación limpia y lanzador comprobado. Advertencia heredada de cuatro ObjectDB al cerrar la herramienta anterior de investigación.

El rig/marcha inicial de estos habitantes queda incorporado; continúan revisión visual y pulido de pesos/manos/vestuario. Otros diseños civiles, capitán/variantes Klaimyr y modelos/escenarios de fauna posterior siguen pendientes. Economía/servicios de mercader y herrero requieren sus decisiones abiertas; no se inventaron precios, recetas o premios. Trabajo local sin push.

## Mercader y herrero costeros · cierre 30/11/2026

Continuación pedida por el creador: dos adaptaciones por referencias de oficio específicas, con reposo/parpadeo y rig común. Mercader con abrigo oliva, faja, bolsa y mapas junto al puesto de Albor; herrero de delantal/tirantes con herramientas y yunque original al sur de las casas de Junco. Presencia ambiental con nombre/colisión; no muestra ofertas ni captura E. Economía, precios, recetas y servicios siguen pendientes.

Informe rector **OFICIOS_COSTEROS.md**. Fuentes estáticas y articuladas, imágenes exactas/SHA-256 y prefabs separados. Generadores de anatomía/rig reutilizados y convertidos en módulos importables; ocho figuras anteriores intactas. La escena grande salbruma.tscn agrega ambos habitantes/yunque y claros de pasto de 3 m, conservando reparto exterior, relieve, dimensiones, rutas y cámara. Sin cambios a project.godot, Documento Maestro o partida personal; sin assets externos ni push.

Verificado: 23/23 de oficios (incluidas uñas/patas y claros), 53/53 tabernas y 77/77 jugabilidad. Movimiento y encargo Uscita con ocho combates/entrega en GPU completos. Importación y lanzador limpios. Capturas/registros en ../OficiosCosteros. Nuevas mallas revisables; no se declaran modelos finales aprobados.

Decisión resuelta el 30/11: el creador eligió al jefe ocre 11 para el Capitán Klaimyr; incorporación descrita debajo. En el cierre de esta tanda todavía no estaba sustituido; sin ficha humana v2 inventada. Continúan pulido de figuras, otros civiles/variantes, economía y hábitats de fauna posterior.

## Capitán Klaimyr ocre · 30/11/2026

Elección explícita del creador: jefe ocre moteado 11 con tridente. Copia jugable derivada de su estudio, 25 huesos, pigmentos originales, prendas/hombrera y arma articulados. Marcha/reacciones/derrota del robusto reutilizadas; presentación de tridente, agarres a dos manos y estocada propios, configurables en Inspector. Fuente estática, catálogo y referencias intactos.

Capitán de La última marea conserva 22 PV/7 daño/15 turnos y motor anterior, requisitos, baja única, EXP incluida en misión, guardado, descanso y retorno automático. No hay ficha v2 nueva ni cambio de recompensas, rutas, cámara o dimensiones. Sin cambios en escenas grandes/project.godot, assets externos o partida personal; trabajo local sin push.

Informe rector **CAPITAN_KLAIMYR_OCRE.md**; capturas/registros en ../CapitanOcre. Preparador de rigs compartido y puntos de entrada separados de robusto/capitán. La selección de diseño está resuelta; quedan revisión visual/movimiento, pulido de pesos/dedos y retopología final. Otros diseños/rigs, fichas humanas v2, economía y hábitats posteriores siguen pendientes.

Verificación de cierre del capitán: 36/36 nuevas, robusto 27/27 y desbloqueos 369/369; movimiento/cámara/agua y encargo Uscita con ocho combates/entrega completos en GPU. Importación y lanzador sin errores. Capturas y registros en ../CapitanOcre. Partida personal y fuentes aprobadas intactas. Sin push.

## Hocicos más cortos · 30/11/2026

Nuevo pedido explícito: acortar trompas/bocas de todos los Klaimyr, incluido el protagonista. Se actualizan trece diseños vigentes y sus tres GLB articulados (15 fuentes nativas/16 GLB). Compresión localizada configurable, continuidad de mandíbula/nariz, ancho y altura conservados; ojos, colores, equipo, huesos y pesos intactos. No se reconstruyen anatomías ni rigs, ni cambian las mecánicas o la partida personal.

Este pedido reemplaza la conservación de las mallas de los informes anteriores; referencias PNG y Documento Maestro intactos. Informe rector **HOCICOS_KLAIMYR.md**, configuración ajustes_hocicos.json y capturas antes/después en ../HocicosKlaimyr. El generador y el actualizador de mallas comparten la corrección, sin acortamiento acumulativo. Trabajo local sin push. Luego se retoman los otros pendientes; esta tanda solo cambia los rostros.

Cierre verificado: 105 controles nativos, catálogo 109/109, Portavoz 50/50, robusto 27/27 y capitán 36/36; movimiento/cámara/agua y encargo Uscita con ocho encuentros/entrega completos en GPU, salida 0. Importación y lanzador correctos, sin errores/advertencias del motor en estas pruebas. Referencias PNG intactas 13/13; partida personal intacta. Capturas/registros en ../HocicosKlaimyr.

## Variantes Klaimyr animadas · 30/11/2026

Frente elegido por el creador: preparar variantes y animaciones. Diez copias nuevas desde sus estudios con hocicos aprobados; rig 25 y poses por arma. Espadas con corte diagonal de una mano, tridentes con estocada/agarres; marcha/reacciones/derrota compartidas. Proporciones, prendas, cola y colores propios; fuentes y modelos anteriores intactos. Tres pieles necesitan asignación regional en lugar de difusión, con pulido manual todavía pendiente.

Caleta conserva sus ocho apariciones, ahora con siete diseños comunes y el mismo cuerpo físico/estadísticas/combate/EXP. Reparto determinista editable por punto, sin consumo de azar ni campo nuevo de guardado. Emboscada reutiliza las claves únicas. Capitán ocre excluido del reparto; élite y otros tres jefes listos en galería, pendientes de asignación narrativa/ficha. No se inventan combates, premios o roles nuevos.

Informe rector **VARIANTES_KLAIMYR_ANIMADAS.md**. **Ver_Klaimyr_Animados.cmd** abre la galería independiente de doce bandidos (marcha/guardia/ataque/impacto/derrota), con referencias y acceso al rig. Catálogo estático y protagonista conservados; sin cambios en escenas grandes, project.godot o partida personal. Fuentes/copias y capturas en sus carpetas y ../VariantesKlaimyr. Trabajo local, sin push.

Cierre verificado de variantes: 189/189 nuevas y 18/18 de galería, robusto 27/27, capitán 36/36, catálogo 109/109, Caleta/audio 54/54 y desbloqueos 369/369. Movimiento y Uscita/entrega completos; importación y accesos correctos. Se corrige la medición temprana de piel del adorno Anómalo mediante caja de referencia en los doce visuales; las pruebas nuevas no presentan errores. Advertencia headless heredada de cuatro ObjectDB documentada. Fuentes, referencias y mallas anteriores intactas; partida personal intacta. Capturas/logs en ../VariantesKlaimyr. Sin push.


## Preparación de asaltantes v2 y prioridad de exploración · 30/11/2026

El creador pide continuar el combate y, después, hacer que la exploración valga la pena. Se prepara una ficha editable de comunes y se ensaya en copias aisladas: siete apariencias, arma por modelo, kit/pasiva N3, patrón, interrupción, victoria, EXP y retorno. 55/55 comprobaciones, más motor 32, kit 36 y pasivas 40, sin fallos. Se corrigen poses invertidas de carga/guardia y su persistencia visual tras una interrupción.

**Pendiente de respuesta:** confirmar la propuesta nivel 1/16 PV/Fuerza 12/Agilidad 8/armadura 1/1d4+1, con mismo perfil para siete apariencias. No se asignó el recurso a las escenas de campaña; comunes y únicos siguen legacy. No presentar COM-01 como cerrado. ASALTANTES_V2_PREPARACION.md detalla el siguiente paso, la retirada que debe conservarse y las regresiones necesarias al activarlo. Sin cambios al mapa, modelos, project.godot, Documento Maestro, partida personal o remoto.

Prioridad posterior registrada: explorar el recorrido existente con desvíos y secretos documentados, empezando por Bajíos/Marismas. Señales, revelación y persistencia antes de ampliar mapa; premios concretos y economía por acordar. No se colocó contenido ni se fijaron recompensas por inferencia.


Verificación final de esta preparación: movimiento/cámara/agua y encargo Uscita con ocho combates y entrega en GPU completos, salida 0. Ensayo de fichas 55/55 y reglas/kit/pasivas 108/108. Capturas y registros en ../AsaltantesV2. La migración en campaña sigue pendiente de confirmar la ficha; no se confunde el ensayo con su activación.


## Asaltantes v2 activados · 30/11/2026

El creador confirmó la ficha provisional propuesta: N1, 16 PV, F12, A8, armadura 1 y 1d4+1. Se activa en los ocho puntos de Caleta y los tres de la emboscada, con el mismo motor, habilidades y pasivas del Guerrero que la fauna actual. Puños/espada/tridente conservan sus gestos y nombres propios, sin diferencias numéricas inventadas. Ficha editable: nucleo/combate/asaltante_prueba.tres. Esta confirmación resuelve el pendiente de la preparación anterior.

Retirada gratuita conservada mediante botón, solo en turno del jugador: guarda heridas, sin EXP ni baja. Victoria automática, derrota/reintento, claves de encargos, bajas hasta descanso y guardado se mantienen. Capitán excluido expresamente de la ficha heredada: sigue ocre, 22 PV/7 daño/15 turnos en legacy; sicario/profeta también pendientes. COM-01 continúa parcial. Informe rector ASALTANTES_V2.md.

Sin cambios al mapa, modelos, project.godot, Documento Maestro, partida personal o remoto. Próximo frente pedido después del combate: exploración con desvíos/secretos documentados y recompensas por acordar; la ficha del capitán aún requiere su propia revisión.


Preferencia del creador (30/11/2026): no abrir repetidamente ventanas del juego ni del depurador durante el trabajo. Hacer las verificaciones en segundo plano, con Godot --headless y consola oculta; no lanzar pruebas gráficas automáticamente. La solicitud actual prevalece sobre la receta histórica de QA con ventana.


Cierre de asaltantes: 933 comprobaciones sin fallos (54 de campaña, 58 de fichas/kit, 189 variantes, 36 capitán, 54 Caleta/audio, 40 ciclo, 108 reglas/kit/pasivas, 25 interfaz y 369 desbloqueos). Encargo del guardia completo; importación final limpia. Reporte/capturas en ASALTANTES_V2.md y ../AsaltantesV2/Activacion. Preferencia posterior del creador: verificaciones sin ventanas de juego/depurador; se cierra la prueba gráfica y se continúa con --headless. Advertencia headless heredada de cuatro ObjectDB registrada en QA-03.


Verificación final sin ventanas: movimiento/cámara/agua completados y encargo Uscita con ocho combates y entrega completado (ENCARGO_V2_FINAL: true), salida 0. Importación final sin ERROR/WARNING; registros sin errores de scripts. Las advertencias heredadas de cierre headless siguen descritas en QA-03. No se vuelve a lanzar el juego ni el depurador.


## Primer hallazgo útil en Bajíos · 30/11/2026

Aprobado por el creador: empezar el ciclo explorar → descubrir → recoger → usar con el arbusto documentado y un consumible curativo. Se coloca en el recorte Godot actual, al sur de la salida de la pasarela, con desvío corto en Z, tierra/raíces y entorno de matas. Primer E revela; segundo E entrega una unidad al inventario real. I → Consumibles permite curarse durante la exploración. Se prueban 6 PV/1 unidad editables y nombre/aspecto genéricos, sin convertirlos en canon.

Recibos por origen y estado revelado conservan premio pendiente/recogido/consumido al continuar y evitan duplicados por carga o descanso. Campos opcionales compatibles con partidas anteriores; sin regalos automáticos. Equipo/Armas/Pasivas conservan sus pestañas. El combate bloquea ese uso, sin inventar costes. Se corrige además la medición de fauna Anómala al aparecer para usar cajas importadas de reposo antes de disponer del esqueleto del render; sin cambiar probabilidad o premios.

Informe rector EXPLORACION_BAJIOS.md. Cambia salbruma.tscn solo para instanciar el prefab y reservar el claro en el pasto; terreno, dimensiones, movimiento, cámara, misiones, modelos aprobados y transiciones previas conservados. No se modifican project.godot, Documento Maestro, remoto o partida personal. Pruebas únicamente en segundo plano, sin ventanas. Próximo paso: revisar el hallazgo con el creador; después roca de Marismas. El cofre de Marismas sigue esperando medio de apertura y premio; separación de etapas continúa en MAP-01/02.


Cierre verificado: 60/60 nuevas, equipo/vida/natación 43/43 y pasivas 25/25; 128 comprobaciones sin fallos. Movimiento/cámara/agua y encargo Uscita completo (ocho combates/entrega) sin ventana; importación final limpia. La prueba nueva fuerza Anómalos de tres especies y no registra errores. Advertencia headless heredada de cuatro ObjectDB en herramientas anteriores, documentada en QA-03. Registros en ../ExploracionBajios. Sin tocar partida personal ni abrir juego/depurador.


## Roca de Marismas · 30/11/2026

Continuación solicitada: segundo hallazgo documentado, junto a la entrada de Marismas antes de la pasarela larga. Fisura/veta, placas y barro; ramal al este sobre tierra firme, colisión dentro de roca visible. Examinar revela y recoger entrega una unidad del mismo curativo provisional de 6 PV, editable. Su clave marismas_roca_01 es independiente del arbusto; ambos se apilan en el inventario y conservan recibos al consumir/cargar/descansar.

Se extrae la lógica existente a mundo/secretos/hallazgo_oculto.gd. Arbusto y roca solo cambian su presentación. Se conserva clave histórica bajios_arbusto_01, nodo y campos guardados. Sin duplicar entregas, cambiar avatar/cámara/terreno/rutas/misiones o inventar otra recompensa. salbruma.tscn agrega prefab y claro; sin cambios a project.godot, partida personal, Documento Maestro o remoto. Informe EXPLORACION_MARISMAS.md. Pruebas sin ventanas.

Siguiente decisión para el cofre de Marismas: medio de apertura, misión costera que lo entrega y premio. No se coloca un cofre funcional por inferencia. Separación de etapas sigue pendiente.


Verificación de roca y compatibilidad: Marismas 35/35, Bajíos 60/60; 95 comprobaciones sin fallos ni errores/advertencias en esos dos scripts. Importación final limpia. Claves/partida anterior, recogidas independientes, colisión visible, recorrido, cámara, curación y descanso comprobados sin ventanas. Registros en ../ExploracionMarismas.


Cierre sin ventanas: movimiento/cámara/agua y encargo Uscita con ocho combates/entrega completados, salida 0. Importación final sin ERROR/WARNING; los 95 controles de hallazgos no registran errores ni advertencias. Advertencia heredada de cuatro ObjectDB al salir de la herramienta anterior de encargos, registrada en QA-03. Altura mínima medida del desvío: 1,103 m. Partida personal y remoto intactos.


## Cofre, llave y primer premio de equipo · 01/12/2026

El creador resolvió las decisiones: llave del jefe pesquero al entregar Levanta las defensas y Brazales sencillos (+1 Defensa, brazos) como premio. Cofre colocado al este del camino tras la pasarela larga de Marismas; cerradura visible, contenido oculto, tapa articulada y soporte nivelado al relieve existente. E abre con llave; otro E recoge; I → Equipo permite equipar sin sustitución automática.

Llaves únicas en I → Objetos clave, otorgadas solo en COMPLETADO. Continuar recupera las pendientes de entregas históricas y las autoguarda, sin repetir EXP, misión o aviso. Llave conservada al utilizarla, convención inicial de prueba. Equipo registra recibos por origen para no duplicar por carga/descanso/reconstrucción; campos nuevos opcionales y guardados anteriores conservados. Interacción/revelación/guardado siguen compartidos con los otros hallazgos.

Informe COFRE_MARISMAS.md. salbruma.tscn agrega cofre/soporte y claro; sin cambiar terreno, dimensiones, cámara, requisitos/objetivos de misiones o project.godot. Sin assets externos, Documento Maestro, partida personal o push. Todas las pruebas sin ventanas. Decisiones de apertura/premio del cofre quedan resueltas; continúan balance/arte de equipo, fuentes/economía y separación de etapas.


Cierre funcional del cofre: 44/44 nuevas, Bajíos 60/60, roca 35/35, equipo/vida/natación 43/43 y desbloqueos 369/369; 551 comprobaciones sin fallos. Importación final limpia; prueba nueva sin errores/avisos, con entrega real del jefe, Defensa de equipo y autoguardado de llave histórica verificados. Las herramientas anteriores conservan el aviso headless heredado de cuatro ObjectDB (QA-03). Registros en ../CofreMarismas; sin ventanas, partida personal o remoto.

Movimiento/cámara/agua y encargo Uscita verificados también sin ventanas: ambas ejecuciones terminaron con salida 0; entrega final ENCARGO_V2_FINAL: true.


## Primer conjunto completo e inventario visual · 01/12/2026

Pedido del creador: mostrar equipo y permitir conseguir un conjunto completo en este acto. Distribución provisional expresamente aprobada: torso inicial, casco por entregar Pesca bajo asedio, brazos en el cofre ya existente, cola por entregar Equipo para sobrevivir. +1 Defensa por pieza, sin bono adicional. Misiones conservan objetivos y requisitos; no entrega anticipada ni equipamiento automático.

Inventario incorpora retrato 3D aislado del personaje vigente y su arma, iconos originales, ranuras seleccionables, procedencia y contador/Defensa. Copia liberada al cerrar o cambiar pestaña; no modifica figura/cámara de exploración. El vestuario intercambiable sobre el cuerpo sigue en EQ-07. Entrega de llaves/equipo comparte procedimiento y recibos; partidas anteriores recuperan premios de misiones entregadas una vez, sin repetir EXP ni sustituir el equipo guardado. Informe PRIMER_EQUIPO_SALBRUMA.md. Sin cambios a salbruma.tscn/project.godot, modelos, terreno, Documento Maestro, partida personal o remoto.

Cierre funcional: primer equipo 58/58, cofre 44/44, vida/equipo/natación 43/43, pasivas de interfaz 25/25 y desbloqueos 369/369: 539 comprobaciones sin fallos. Importación final sin ERROR/WARNING; cinco herramientas funcionales sin errores/avisos. Movimiento/cámara/agua completados, salida 0, con aviso heredado ObjectDB en la herramienta de captura (QA-03). Registros ../EquipoPrimerActo. Pruebas sin ventanas; no se afirma revisión gráfica nueva del retrato.

Movimiento/cámara/agua y encargo Uscita con ocho combates y entrega completados sin ventanas, salida 0; ENCARGO_V2_FINAL: true. Las dos herramientas de captura conservan únicamente el aviso heredado de cuatro ObjectDB al cerrar (QA-03).

## Ajuste de daño Uscita · 01/12/2026

El creador reduce en 1 el daño del Uscita: pasa de 2–4 a 1–3; crítico máximo 3. Cambio editable en enemy.weapon.flatDamage (0 → −1) del JSON de combate. Ataque, Defensa, iniciativa, vida y demás rivales conservados.

Verificado sin ventanas: motor 36/36 (incluye los tres resultados de daño y crítico del Uscita), kit 36/36, importación sin ERROR/WARNING, movimiento/cámara/agua y encargo Uscita completo con ocho combates/entrega, salida 0 y ENCARGO_V2_FINAL: true. El encargo conserva el aviso headless heredado de cuatro ObjectDB al cerrar (QA-03). Registros ../AjusteUscita. Sin tocar partida personal ni remoto.

## Primer puesto de comercio · 01/12/2026

Continuación del ciclo de equipo por pedido del creador. Valores provisionales explícitamente aprobados: 20 monedas de prueba por entregar La última marea, curativo compra 5/venta 2, tres unidades iniciales y sin reposición por descanso. El Maestro reserva restauración del comercio para el desenlace de Albor: servicio habilitado por El rostro del engaño COMPLETADO, conservando cierre y visión actuales. Antes el mercader responde con E que sigue cerrado.

Monedero con recibos, oferta/catálogo editables y transacciones de una unidad que actualizan saldo/bolsa/stock antes de avisar/guardar. Inventario muestra saldo; el puesto pausa exploración, muestra precios/cantidades/bloqueos, cierra con Esc y libera referencias al cambiar escena. Curativo comprado usa los mismos 6 PV y los recibos de secretos no se borran por vender o usar. Pagos históricos se recuperan una vez sin EXP extra; stock y saldo gastado persisten. Primer conjunto, llaves y objetos de misión fuera del comercio.

Informe COMERCIO_ALBOR.md. Se extiende el prefab pequeño del mercader, sin cambiar salbruma.tscn/project.godot, modelos, movimiento/cámara, Documento Maestro, partida personal o remoto. No hay assets externos. EQ-04/06 siguen parciales; forja/recetas, otras mercancías y vestuario 3D siguen pendientes. Pruebas únicamente sin ventanas.

Cierre funcional: comercio 31/31, puesto real 36/36, oficios 21/21 sin render, Bajíos 60/60, primer equipo 58/58 y desbloqueos 369/369: 575 comprobaciones sin fallos. Dos mediciones GPU de uñas omitidas expresamente por el modo sin ventanas, sin cambiar modelos. Un waypoint del bot de Bajíos falló en una ejecución y el reintento completo pasó sin cambiar el recorrido; causa sin determinar. Importación final limpia y movimiento/cámara/agua completos. Avisos ObjectDB heredados en herramientas anteriores (QA-03). Registros ../ComercioAlbor; pruebas nuevas limpias, sin tocar partida personal o remoto.

Verificación general cerrada: movimiento/cámara/agua y encargo Uscita con ocho combates y entrega completados sin ventanas, ambos con salida 0; ENCARGO_V2_FINAL: true. Registros finales sin ERROR ni SCRIPT ERROR; sin cambios a la partida personal o al remoto.

## Profeta y bardo por referencias aprobadas · 01/12/2026

El creador adjuntó las imágenes correctas de ambos personajes. Se crean fuentes Blender y GLB originales articulados, por esas referencias y para revisión. Profeta carmesí con capucha/rostro negro/ojos rojos y ornamentos; bardo de sombrero púrpura/pluma, bigote/perilla, jubón, capa y laúd agarrado a la mano. Dos rigs de 21 huesos reutilizan FiguraHabitante; fuentes conservan piezas y PNG cotejadas por SHA-256.

Solo el profeta reemplaza su visual temporal de Albor. El creador eligió preparar modelo y encuentro del bardo sin ampliar el mapa: prefab para Praderas con diálogo funcional de prueba, aceptar/posponer, seguimiento y campos persistentes por escena; no hay instancia adelantada en campaña. Canciones y cifras siguen pendientes, sin bonos o turnos nuevos. Profeta conserva 22 PV/5 daño/15 turnos en legacy; nuevo script usa los contratos visuales existentes. Sicario/protagonista y demás modelos se conservan.

Informe PROFETA_Y_BARDO.md; galería herramientas/galeria_profeta_bardo.tscn y renders CPU en ../ProfetaYBardo. Aprobación de imágenes no equivale a aprobación de estos modelos. Sin cambios a escena grande, project.godot, terreno, cámara, armas, Documento Maestro, partida personal o remoto. Ninguna ventana de juego/editor/depurador abierta; revisión mediante renders de Blender en segundo plano.

Cierre verificado: 23/23 nuevas de modelos, gestos y encuentro preparado; 369/369 desbloqueos; investigación completa de Albor y movimiento/cámara/agua/encargo Uscita con ocho combates/entrega aprobados, salida 0. Importación final limpia y galería sin guardado comprobada. Cuatro renders CPU inspeccionados y PNG cotejadas por SHA-256. Prueba nueva sin errores; avisos ObjectDB heredados en herramientas anteriores (QA-03). Renders son de Blender, sin ventanas de juego/editor/depurador. Profeta integrado; bardo preparado, sin instancia en campaña o cambios de mapa. Modelo para revisión, no aprobación artística final.

## Correcciones de costa y combate · 02/12/2026

Escorpión es postura equipada desde N2, persistente durante cada pelea, separada de las técnicas activas y visible bajo turno/lugar. Selector propio en I; migración de la antigua elección libera la técnica del instructor. El registro admite ampliar posturas al implementar sus efectos: las posteriores aún no están simuladas.

Emboscada: advertencia de descanso, tres duelos consecutivos del motor compartido, conservación de PV, sin exploración/curación/equipo/retirada entre ellos y sin duplicar claves. El capitán ya usa ficha v2 y límite 15; se propone como prueba editable N2, F14, A8, armadura 2, daño 4–7 y 22 PV. Sicario/profeta permanecen en legacy.

Asaltantes comunes en recorte separado fuera de la vista del mundo civil, con barca de Albor habilitada por Mermar sus filas y retorno. Se conserva el mismo jugador, guardado y ruta persistente de la manada. Se adopta el acceso exterior al muelle sin abrir la ciudad ni adelantar sus encargos. Mapa local y brújula siguen el recorte; el fondo del combate usa su terreno. Arena/pasto costero coordinados, olas −40 dB/alcance 7 m sin amplificación por salto, viento −38 dB y pasos propios estables. Herrería transitable con herrero/yunque dentro; empalizadas fuera de pasos y muelle.

Revisión visual del anexo regional v66: Albor está ligeramente al este de Junco y debería quedar al noroeste; Cayo está al norte de Albor y debería quedar al sur. El plano actual representa las posiciones físicas; la redistribución conjunta de cauce/ciudades/accesos queda pendiente de trabajo específico con esta referencia. Informe CORRECCIONES_COSTA_Y_COMBATE.md. Modelos de profeta/bardo y resto de contenido preservados; sin ventanas, assets externos, partida personal o remoto. Se modificó la escena grande mundo/salbruma/salbruma.tscn.

Verificación de cierre: importación 0 ERROR/0 WARNING; costa integrada 45/45, audio/salto/fondo 58/58, capitán 36/36, fichas 58/58, desbloqueos 369/369, pasivas/interfaz 25/25, kit 36/36, pasivas 40/40, reglas 36/36, probabilidades 11/11 y habilidades jugables sin fallos. Movimiento/cámara/agua y encargo Uscita completos, salida 0 y ENCARGO_V2_FINAL true. Sin ventanas ni partida personal. Aviso de cuatro ObjectDB en la herramienta de audio anotado como QA-03 heredado.

## Reconocimiento de Junco y dos visitas al Bastión · 02/12/2026

Decisiones finales del creador: Mermar sus filas se realiza en Junco con exactamente siete exploradores de misión; se elimina la barca de Albor. Ruta vigente: Pesca bajo asedio → defensas y cuero → Mermar sus filas → Sospechas en la calma → rescate → última marea. Se conservan misiones históricas iniciadas, bajas/EXP únicas y premios; descansar no repone reconocimiento, emboscada o desenlace.

Caleta de las Redes Rotas (3 etapas) → Campamento del Reflujo (1) → Bastión Sumergido (5) implementados como greybox aislado con cruces automáticos bidireccionales, fundido compartido, entradas seguras y rótulo físico solo entre SubZonas. Primer acceso al aceptar rescate desde la ribera de Junco. El creador eligió DOS visitas: rescatar en Cautiverio, volver/entregar en Junco, aceptar La última marea y regresar. Campamento advierte del peligro antes de entrar al Bastión en la segunda visita. Núcleo habilitado por esa misión: dos soldados y capitán consecutivos, sin acciones libres ni curación entre duelos. Guardar/continuar mantiene los vencidos y reanuda la secuencia restante sin EXP repetida.

Acceso provisional aprobado sin buceo: cámaras interiores transitables. Separación técnica de 360 m, no distancias geográficas; cámara/movimiento/nado y motor de combate se reutilizan. Los soldados usan ficha común provisional existente, el capitán conserva ficha editable y límite 15. Fuente/modelos de profeta y bardo intactos. Informe RECONOCIMIENTO_Y_BASTION.md. Se modifica salbruma.tscn; sin project.godot, assets externos, Documento Maestro, partida personal o remoto.

Pendiente real: reubicar Albor al noroeste y Cayo al sur ajustando río/accesos; completar aislamiento del resto del mapa, composición/arte finales del ramal, buceo y balance de los soldados. La aprobación de acceso temporal no cierra el diseño submarino.

Verificación final: importación de Godot con 0 ERROR/0 WARNING; 745 comprobaciones sin fallos: reconocimiento 57, rama completa 69, asaltantes/retirada 47, audio/caleta 57, capitán 36, ciclo de descanso 40, costa 39 y desbloqueos 400. Movimiento/cámara/agua y encargo Uscita completos, salida 0 y ENCARGO_V2_FINAL: true. Sin ventanas ni uso de la partida personal. La herramienta histórica de desbloqueos conserva únicamente el aviso de cuatro ObjectDB al salir (QA-03); las demás ejecuciones finales indicadas y la importación no registran errores/avisos. No se realizó una nueva revisión gráfica manual.

## Albor, Cayo y río reubicados · 02/12/2026

Trabajo autorizado tras cerrar reconocimiento/Bastión. Albor al noroeste de Junco (0,−161), Cayo al sur de Albor (34,−120); río con curva occidental y ensanche insular, Faros/Gruta y sendero adaptados. Se trasladan casas, habitantes, taberna, instructor, mercader, patio, investigación, fauna, arena, botes y llegadas conservando sus dimensiones internas/IDs. Mapa y brújula reflejan geometría real. El acceso a Albor sigue exigiendo siete entregas de Junco.

Continuar adapta una vez las posiciones históricas de Albor/Cayo/Faros/Gruta, con revisión geográfica local y sin borrar progreso. Nueva llamada opcional de Guardado a la escena; contenido de otros escenarios conservado. PV, EXP, equipo y dinero se prueban tras la migración. Las recompensas históricas preexistentes conservan sus recibos. Se mantiene el ramal de nueve etapas y las dos visitas al Bastión.

Informe REUBICACION_REGIONAL_SALBRUMA.md. Se modifica salbruma.tscn y el terreno regional; sin project.godot, modelos, combate, paquetes externos, Documento Maestro, partida personal o remoto. La reubicación regional de Albor/Cayo queda resuelta en el prototipo. Próximos pendientes: composición visual final y aislamiento de los otros escenarios; contenido de montaña y buceo siguen sin implementar. Verificaciones sin ventanas.

Cierre verificado sin ventanas: importación 0 ERROR/0 WARNING; 719 comprobaciones sin fallos (reubicación/migración 44, admisión/inventario 70, vida/equipo/natación 43, desbloqueos 400, comercio 36, ramal Bastión 69 y reconocimiento 57). Primera tanda de Albor completa —botes, arena, cinco Krabchio y gruta— e investigación completa del profeta aprobadas. Movimiento/cámara/agua y encargo Uscita terminaron con salida 0; ENCARGO_V2_FINAL: true. Relieve calculado inspeccionado, sin afirmar una captura nueva de cámara. Solo las tres herramientas históricas de Albor/investigación/natación conservan el aviso de cuatro ObjectDB al cerrar (QA-03); sin errores de scripts/recursos en los registros finales. Partida personal y remoto intactos.

## Revisión visual del mapa y siete Krabchio · 02/12/2026

El creador indicó que la primera reubicación no reproduce la composición esperada. La geografía anterior es una implementación técnica, no una composición visual aprobada. Se acordó un nuevo esquema tras la revisión, todavía pendiente de implementar. No se reubicó nada en este ajuste puntual de población.

Esquema acordado: Inicio/Bajíos → Junco con Uscita durante el recorrido; Junco → Marismas/Faros → Albor con Uscita y Escariones accesibles antes de la admisión a Albor; salida a montaña desde Albor, con Bardo en Praderas antes del Paso de los Vientos/Riscabruna. Se propone bote de Junco al ramal separado Caleta–Campamento–Bastión, conservando dos visitas y requisitos de rescate/desenlace. Cofre existente de Marismas conservado como el del segundo camino; aprobado uno nuevo en el primer camino con un consumible de curación y sin llave. Arbusto/roca siguen independientes. Esquema registrado, aún sin aplicar rediseño, bote o cofre nuevo.

Corrección inmediata solicitada: la misión del Cayo pedía cinco y había seis Krabchio configurados; ahora pide SIETE y su población es de SIETE. Ofertas/contador coinciden. No se reinician misiones cumplidas/entregadas ni se repiten premios; una activa con cinco conserva 5/7. Se conservan bajas y reposición por descanso. Escena grande salbruma.tscn solo cambia cantidad 6→7 en Krabchios; sin reubicaciones, modelos, reglas de combate, Documento Maestro, partida personal o remoto. Pruebas sin ventanas.

Verificado sin ventanas: misión y diálogo piden siete, siete apariciones reales, siete combates hasta 7/7 y entrega correcta, guardado parcial y estados históricos 5/7–cumplido–entregado conservados. Primera tanda de Albor y gruta completas, salida 0. Importación 0 ERROR/0 WARNING; movimiento/cámara/agua y encargo Uscita completos, salida 0 y ENCARGO_V2_FINAL true. Registros ../KrabchioSiete. Aviso ObjectDB heredado al cerrar las herramientas históricas de Albor y movimiento (QA-03), sin errores de scripts/recursos.

## Rediseño de recorridos aplicado · 02/12/2026

El creador autorizó aplicar el esquema completo acordado. Inicio/Bajíos más compacto hasta Junco con Uscita y cofre curativo sin llave; Marismas más al oeste de Junco, Faros/Gruta interiores antes de Albor con Uscita y Escariones; cofre de Marismas/llave/brazales y siete Krabchio conservados. Bote del muelle de Junco a Caleta y retorno por E; ramal separado y dos visitas al Bastión, advertencias y cadena soldados/capitán conservadas.

Se conecta Albor con un primer tramo de Praderas, encuentro del Bardo y aproximación al Paso de los Vientos; admisión por las siete entregas de Albor. Bardo acepta/pospone y acompaña con persistencia. Riscabruna, su contenido y las canciones siguen pendientes. No se declara construida la región montañosa completa ni las tres etapas finales de Praderas; esta entrega incorpora su conexión y encuentro.

Informe REDISENO_DE_RECORRIDOS_SALBRUMA.md. Terreno, senderos, pasarelas, muelles, mapa y brújula coordinados; movimiento/cámara/combatientes se conservan. Revisión geográfica 2 para continuar partidas de ambos trazados anteriores sin duplicar premios. Pruebas sin ventanas; fuente/modelos aprobados, project.godot, Documento Maestro, partida personal y remoto intactos. Se modifica la escena grande salbruma.tscn.

Cierre verificado el 03/12/2026: importación final 0 ERROR/0 WARNING; 689 comprobaciones sin fallos: rediseño/recorridos/cofre/Bardo/guardado 76, cofre de Marismas 44, reconocimiento 57, dos visitas al Bastión 69, desbloqueos 400 y vida/equipo/natación al Cayo 43. Primera tanda de Albor con siete Krabchio y gruta, investigación completa hasta el profeta, movimiento/cámara/agua y encargo Uscita aprobados con salida 0; ENCARGO_V2_FINAL true. Recorridos costeros, desvío de gruta, acceso al muelle y camino del Bardo probados físicamente sin salto o nado obligatorio. Plano calculado con el terreno actual inspeccionado en ../RedisenoSalbruma/Mapa_Salbruma_Redisenado.png; no se presenta como captura de cámara. Todas las pruebas sin ventanas y con partidas temporales. Avisos ObjectDB heredados en algunas herramientas históricas (QA-03), sin errores de scripts/recursos en registros finales. Sin cambios a la partida personal o publicación remota.

Verificación complementaria de esta base: importación y menú mediante el lanzador habitual correctos; recorrido/movimiento/cámara/agua completados y `ENCARGO_V2_FINAL: true`. El ensayo base de encargos conserva el aviso de cierre de cuatro instancias ObjectDB (QA-03 histórica); no hubo errores de scripts ni recursos en las ejecuciones finales. No se presenta ese aviso como resuelto.
