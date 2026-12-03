# Primer hallazgo útil de Bajíos

**Actualización vigente 02/12:** el rediseño acordado ya está aplicado en REDISENO_DE_RECORRIDOS_SALBRUMA.md. Reemplaza las posiciones anteriores y el acceso a pie de Junco a Caleta: ahora se embarca en el muelle. Se conservan claves, premios y las dos visitas al Bastión.

30/11/2026. El creador aprobó empezar por el arbusto documentado, un consumible de curación y el ciclo explorar → descubrir → recoger → usar. Se adapta al mapa Godot existente. No se amplía hacia Marismas ni se cierra la separación pendiente de etapas.

## Probar

Acceso habitual → Continuar. Después de cruzar la pasarela de Bajíos hacia Puerto Junco, buscar el desvío hacia el sur del mapa. Tierra compactada entre matas lleva a un arbusto con raíces expuestas y tierra ligeramente hundida.

1. E · Examinar raíces expuestas desplaza el follaje y revela el hueco y el objeto. Antes no se dibuja ninguno de los dos.
2. Otra pulsación de E recoge una unidad. La repetición de teclado al mantener E no ejecuta una segunda interacción.
3. I → Consumibles → Usar recupera hasta 6 PV durante la exploración. La vida completa conserva el objeto; una curación parcial gasta una sola unidad, sin exceder el máximo.

La recogida avisa dónde encontrarlo en el inventario. No hay cofre ni segundo premio en este secreto, EXP de descubrimiento o requisito de misión añadido. El uso en combate queda bloqueado, sin inventar un coste de turno. El hueco es una presentación visual sobre el suelo existente, sin caída ni teletransporte.

## Provisional y editable

El tipo curativo y el ciclo fueron aprobados; se eligieron **1 unidad / 6 PV** como valores iniciales de prueba. No se declaran canon ni balance definitivo. Nombre funcional y envase geométrico temporal; sin identidad narrativa o assets nuevos de terceros.

- Objeto: objetos/consumibles/curacion_prueba.tres. Nombre, descripción y curación exportados; el panel muestra la cifra real del recurso.
- Hallazgo: mundo/secretos/arbusto_bajios.tscn, instancia SecretoBajios en salbruma.tscn. Clave global única, recompensa, cantidad, puntos locales del desvío, ancho y referencia de terreno exportados.
- Posición inicial técnica: X -12 / Z 31, al sur del final de la pasarela. Altura apoyada en el relieve. Botón Actualizar decoración al recolocar en el editor; reconstruir no reinicia la recogida. El claro de pasto se recalcula al cargar o volver a repartir la escena.
- Jerarquías Visual/Arbusto, RaicesExpuestas, MatasVecinas, Desvio, Hueco y ConsumibleOculto. Materiales básicos del shader existente y geometría original; sin colisiones nuevas que bloqueen al jugador.
- Pasto reserva solo ese claro y su acceso. Mantiene las mismas muestras de azar y el reparto exterior; no cambia el trazado principal, alturas, dimensiones ni recursos de terreno.

## Guardado e integración

BolsaConsumibles usa un catálogo independiente de armaduras y objetos de misión. Guarda cantidades y recibos por origen. Reclamar entrega y registra juntos; consumir conserva el recibo. La clave del hallazgo no depende del nombre del nodo o su posición.

Jugador incorpora un campo opcional consumibles, conservando el formato de partida versión 1. El secreto guarda aparte si fue revelado. Un recibo del jugador impide otra entrega aunque falte el estado local, y las señales de restauración mantienen la presentación coherente. Continuar entre revelar y recoger conserva el premio pendiente; continuar después de usar conserva el hueco vacío. Descansar repone las manadas, no este premio único.

Una partida antigua sin esos campos empieza con bolsa vacía y secreto sin descubrir, sin regalos ni deducción de hallazgos históricos. La entrega, la curación y el consumo solicitan el guardado diferido existente. Se filtran cantidades inválidas, identificadores desconocidos y estados locales malformados. No se define todavía una economía, rareza, peso o capacidad de inventario.

Inventario agrega Consumibles después de Equipo/Armas/Pasivas, conservando sus índices anteriores. HUD y aviso de recogida reutilizan la interfaz existente. Avatar, cámara, combate, estilos, piezas, misiones y recompensas previas se conservan.

## Corrección encontrada al verificar

Una aparición Anómala podía pedir la medición de una piel antes de que el servidor de render registrara su esqueleto. RasgoAnomalo usa ahora la caja importada de reposo en ese camino; conserva las cajas explícitas de modelos que ya las proporcionan. No cambian probabilidades, premio ni diseño de Anómalos. La prueba fuerza Uscita, Escarión y Krabchio al aparecer, sin depender de que ocurra al azar.

## Verificación

- 60/60 comprobaciones nuevas: datos inválidos, recorrido físico, claro de pasto, cámara, estados ocultos/revelados, teclado, recogida única, inventario, curación completa/parcial/editable, autoguardado mientras el inventario pausa, continuación antes/después de recoger/consumir, descanso, partida anterior, bloqueo en combate y aparición Anómala forzada de tres especies.
- 43/43 de vida/equipo/natación y 25/25 de elección/persistencia de pasivas. Total: 128 comprobaciones sin fallos.
- Movimiento/cámara/agua y encargo Uscita con ocho combates y entrega completos, salida 0, sin ventana.
- Importación final Godot 4.7.2: salida 0, sin ERROR/WARNING. Prueba nueva sin errores ni advertencias. Algunas herramientas anteriores conservan la advertencia de cuatro ObjectDB al salir en headless, ya registrada en QA-03.
- Altura mínima en los puntos del desvío: 0,932 m; recorrido real completado sin nado obligatorio. Pasto ausente del claro, vegetación conservada alrededor.

Registros finales: ../ExploracionBajios/prueba_exploracion_bajios.log y sus regresiones. exploracion.log/.err conservan la primera ejecución que permitió detectar la medición prematura de piel; no describen el resultado corregido.

Herramienta principal: herramientas/prueba_exploracion_bajios.gd. Partidas por proceso en .godot; la partida personal no se abre ni se modifica. Sin ventanas de juego, editor o depuración, por preferencia del creador. No se afirma revisión visual de arte final ni se generan capturas abriendo el juego.

## Continuación

Primero revisar la legibilidad y el valor del hallazgo con el creador. Después, la roca documentada de Marismas puede usar el mismo catálogo, inventario y recibos con otra presentación. El cofre de esa zona mantiene pendientes su medio de apertura y su recompensa; no se incorporó en esta entrega.


## Actualización posterior · roca de Marismas

La continuación pedida por el creador añade el segundo hallazgo documentado. Interacción y guardado se extraen a hallazgo_oculto.gd; secreto_de_arbusto.gd conserva solo su presentación. El prefab declara explícitamente la misma clave histórica bajios_arbusto_01 y conserva nodo, posiciones y datos. Ambas recogidas son independientes. Informe vigente de esa extensión: EXPLORACION_MARISMAS.md.
