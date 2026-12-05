# Primer equipo de Salbruma · 01/12/2026

## Decisiones del creador

Distribución provisional aprobada en el chat: cabeza, torso, brazos y cola. Cada pieza aporta +1 Defensa, editable; el conjunto completo aporta +4 por suma de piezas. No hay bono adicional por conjunto, compra, receta, moneda ni probabilidad de botín nueva.

| Ranura | Pieza | Obtención |
| --- | --- | --- |
| Torso | Protección sencilla | Protección inicial existente; no se sustituye ni se vuelve a regalar. |
| Cabeza | Arnés protector sencillo | El pescador entrega al entregar **Pesca bajo asedio**. |
| Brazos | Brazales sencillos | Cofre de Marismas, con la llave de **Levanta las defensas**, como ya estaba aprobado. |
| Cola | Protector de cola | El pescador entrega al entregar **Equipo para sobrevivir**. |

El conjunto se puede completar en el recorrido actual de Puerto Junco y Marismas, antes de viajar a Puerto Albor. Aceptar o cumplir el objetivo no entrega las piezas: hay que volver y entregar al pescador. Los objetivos y requisitos de los encargos se conservan.

Desde el 05/12, el antiguo casco se presenta como arnés de cuero adaptado a la cabeza del Portavoz. Conserva el ID histórico `casco_sencillo`, +1 Defensa y la entrega existente; continuar una partida no pierde ni duplica la pieza. El criterio aprobado para futuras cabezas no humanoides es protección abierta adaptada a su anatomía. Detalles y límites en EQUIPO_VISIBLE_PORTAVOZ.md.

## Probar en la partida

I → Equipo muestra una copia 3D del personaje actual con su arma activa y cuatro ranuras con iconos. Las piezas de la bolsa indican si están equipadas. Seleccioná una ranura o una pieza y pulsá Equipar; Quitar retira solo la pieza de esa ranura y conserva su propiedad. Una ranura vacía selecciona una pieza disponible de ese tipo, si la llevás. El detalle muestra Defensa, nivel, procedencia y la comparación de Defensa total al pasar sobre Equipar.

El contador de ranuras ocupadas y Defensa total permite comprobar el primer conjunto: **4 / 4 · Defensa +4**. Armas, Pasivas, Consumibles y Objetos clave mantienen sus pestañas y bloqueos. La clase sigue siendo Guerrero y equipar armadura no enseña estilos.

Desde el 05/12, el primer conjunto también se ve sobre el Portavoz: cuatro apariencias originales provisionales se actualizan al equipar o quitar, en exploración, retrato y próxima pelea. No constituyen arte final aprobado. La ropa base se conserva y reaparece al retirar las armaduras. El retrato no modifica al personaje del mundo, libera su copia al cerrar/cambiar pestaña y la reconstruye al regresar; no corre animación ni audio continuo. Guía de edición, imágenes y verificación en **EQUIPO_VISIBLE_PORTAVOZ.md**.

## Recursos y persistencia

- Encargo.recompensas_equipo es una lista de PiezaArmadura editable desde el Inspector. Reutiliza EquipoJugador.recibir y los recibos por origen existentes, con clave encargo:<id_encargo>:<id_pieza>. La pieza y su recibo se conceden juntos antes del guardado diferido.
- El mismo procedimiento concede llaves y equipo al entregar y al recuperar recompensas históricas. No se duplica lógica de entrega ni se repite experiencia.
- Al continuar una partida con estas misiones ya entregadas, recupera solo sus piezas pendientes y las autoguarda. No las equipa automáticamente ni altera las ranuras guardadas. Una segunda carga o descanso no las duplica.
- PiezaArmadura ahora incluye icono, descripcion y obtencion. Los cuatro SVG originales del proyecto comparten la paleta costera y no usan archivos externos. Valores, requisitos y recompensas siguen editables.
- Se conserva la versión de guardado: no se necesitan nuevos campos obligatorios, porque los recibos de equipo ya existían. Se prueban rutas temporales aisladas y no la partida personal.

## Verificación

- Primer equipo: **58/58**. Entregas reales por E, objetivos sin recompensa anticipada, cofre existente, cuatro piezas equipables, Defensa real del motor, inventario a 1280×720, retrato aislado con encuadre geométrico de modelo/cola/arma, cambiar pestaña/cerrar, persistencia y recuperación histórica sin duplicados ni EXP extra.
- Cofre de Marismas: **44/44**; llave, cierre, premio pendiente y recogida conservados.
- Vida/equipo/natación: **43/43**. Se actualizan dos expectativas históricas: con Junco ya entregado debe recuperar casco/cola, conservando solo torso equipado y sin regalar los brazales del cofre. Archivo de prueba único por proceso y limpieza al terminar.
- Pasivas de interfaz **25/25** y desbloqueos de misiones **369/369**. Total **539 comprobaciones sin fallos**.
- Importación final: salida 0, sin ERROR/WARNING. Las cinco herramientas funcionales anteriores no registran errores ni advertencias en esta ejecución. Movimiento/cámara/agua completados, salida 0; la herramienta de captura conserva el aviso heredado de cuatro ObjectDB al salir (QA-03).

Registros en ../EquipoPrimerActo.

Pruebas con Godot 4.7.2 --headless y consola oculta, por preferencia del creador. Sin abrir juego, editor ni depurador. No se afirma inspección gráfica nueva del retrato; se comprueban su aislamiento, ciclo de vida, arma y dimensiones de interfaz.

## Archivos y alcance

Se modifican el inventario, la ficha de armadura y sus cuatro recursos, las dos fichas de misión, la entrega del jugador y el campo opcional de recompensa en Encargo. Se agregan retrato, cuatro iconos y prueba de integración. No se modifica salbruma.tscn, project.godot, movimiento, cámara, modelos aprobados, Documento Maestro o remoto. Informe y notas de continuidad se actualizan juntos.

Siguen pendientes más fuentes de botín, mercancías, economía y recetas/forja. El vestuario intercambiable del primer conjunto del Portavoz queda implementado como prototipo; su arte final y otros cuerpos conservan sus revisiones propias. Este primer conjunto no cierra esos sistemas ni define recompensas de otros actos.

Movimiento/cámara/agua y encargo Uscita con ocho combates y entrega completados sin ventanas, salida 0; ENCARGO_V2_FINAL: true. Las dos herramientas de captura conservan únicamente el aviso heredado de cuatro ObjectDB al cerrar (QA-03).
