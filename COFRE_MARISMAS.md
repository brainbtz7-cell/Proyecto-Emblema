# Cofre de Marismas: llave y primer premio de equipo

01/12/2026. Decisiones explícitas del creador: llave otorgada por el jefe pesquero al entregar **Levanta las defensas**; premio **Brazales sencillos, +1 Defensa, ranura brazos**, con valores existentes editables. Resuelve las decisiones abiertas de EXPLORACION_MARISMAS.md sin modificar el Documento Maestro.

## Probar

1. Aceptar Levanta las defensas después de las dos primeras entregas de Junco, construir sus tres defensas y volver al jefe pesquero para entregarlo. Aceptar o cumplir el objetivo no concede la llave.
2. La llave aparece en I → Objetos clave. El jefe informa de ella en el cierre existente y el HUD indica la pestaña correcta.
3. Al salir por el extremo norte de la pasarela larga de Marismas, buscar el ramal hacia el este y el cofre de madera sobre un pequeño soporte de carga.
4. Sin llave, E examina el cierre y el cofre permanece cerrado. No muestra ni nombra su premio o la misión que lo habilita.
5. Con llave, E abre la tapa y revela el premio. Otro E recoge los brazales. I → Equipo → seleccionar Brazales sencillos → Equipar permite llevarlos en brazos y sumar un punto de Defensa.

La pieza no se equipa automáticamente ni reemplaza otra ya usada. La Defensa se aplica al combate por el sistema existente; no es reducción directa de daño. La llave se conserva como objeto único después de utilizarla. Esta conservación es la convención inicial de prueba, sin coste o consumo nuevo.

No hace falta nueva partida: si el encargo ya estaba entregado, Continuar recupera la llave pendiente una sola vez y la autoguarda después de restaurar la escena. No repite EXP, diálogo, progreso o entrega, ni abre el cofre o regala los brazales.

## Reutilización y configuración

- Encargo.recompensa_llave y objetos/llaves/cofre_marismas.tres relacionan la recompensa de entrega con la condición del cofre. El campo es opcional; solo se configura en puerto_junco_jefe_defensas.tres.
- LlavesJugador guarda propiedad única por ID, con catálogo separado de consumibles/armaduras. Panel de Objetos clave después de las cuatro pestañas anteriores, conservando sus índices y atajos.
- cofre_marismas.tscn declara clave marismas_cofre_01, llave requerida, pieza y cantidad. Tamaño, soporte, recorrido y aviso son editables. Sin llave configurada no se abre.
- HallazgoOculto conserva interacción, revelación, serialización y reconstrucción. Nuevos puntos de extensión delegan únicamente el destino del premio, recibo y presentación; arbusto y roca mantienen sus implementaciones y claves anteriores.
- EquipoJugador.recibir admite un origen opcional y registra la pieza y su recibo antes de notificar cambios. Los demás usos de recibir conservan su contrato. Continuar, descansar, repetir E, perder el estado local del cofre o reconstruir la decoración no duplican el premio.
- Avisos de hallazgo indican Equipo u Objetos clave según corresponda; los consumibles conservan su destino anterior.

Guardado versión 1 compatible: llaves del jugador y orígenes de equipo son campos opcionales; cofre conserva el estado revelado como los otros hallazgos. Las cantidades y piezas anteriores no se reemplazan. La compatibilidad no concede armaduras ni EXP históricas. Los datos inválidos o llaves desconocidas se filtran al restaurar.

## Montaje

Posición técnica X -50 / Z -106, después de la pasarela, fuera del trazado principal. La plataforma se nivela con apoyos al relieve existente, sin cambiar sus alturas. Cuerpo y plataforma tienen colisión dentro de geometría visible; el acceso se mantiene libre y se despeja solo el pasto del ramal.

Figura original de geometría simple: madera, bandas, bisagras, cerradura visible y tapa articulada. Dos piezas geométricas temporales representan los brazales dentro del cofre, ocultas hasta abrir. Materiales del proyecto, sin assets externos ni arte final. El vestuario 3D del personaje al equipar armaduras sigue pendiente en EQ-07; aquí se integran propiedad, ranura y estadísticas.

salbruma.tscn agrega el prefab y su claro local. No cambian terreno, dimensiones, agua, cámara, movimiento, natación, transiciones, clase, armas o requisitos/objetivos de misión. project.godot, Documento Maestro, partida personal y remoto no se modifican.

## Verificación

- 44/44 nuevas: llave única, encargo real por E, aceptación/construcción sin premio anticipado, entrega del jefe, cierre informativo, llave en inventario, acceso físico al cofre, bloqueo, apertura animada, premio pendiente, recogida única, equipar +1 Defensa real, guardado/descanso, reconstrucción y compatibilidad/autoguardado de llave histórica sin EXP extra.
- Bajíos 60/60 y roca de Marismas 35/35 conservados con la misma base.
- Vida/equipo/natación 43/43 y desbloqueos de misiones 369/369. Total: 551 comprobaciones sin fallos.
- Importación final Godot 4.7.2: salida 0, sin ERROR/WARNING. Prueba nueva y dos secretos sin errores/advertencias. Las herramientas anteriores de equipo y misiones conservan el aviso headless de cuatro ObjectDB al salir, registrado en QA-03.

Registros en ../CofreMarismas. Herramientas usan archivos aislados por proceso y se ejecutan sin ventanas de juego, editor o depuración. No se afirma revisión visual de arte final. Algunas herramientas anteriores conservan la advertencia headless de cuatro ObjectDB al salir, registrada en QA-03.

## Continuación

Revisar el valor de explorar y equipar este primer premio. Siguen pendientes el balance/identidad visual definitivos de objetos, fuentes adicionales de equipo, economía/forja y la separación del recorrido en etapas. El cofre actual no define recompensas de otros escenarios.

Movimiento/cámara/agua y encargo Uscita verificados también sin ventanas: ambas ejecuciones terminaron con salida 0; entrega final ENCARGO_V2_FINAL: true.
