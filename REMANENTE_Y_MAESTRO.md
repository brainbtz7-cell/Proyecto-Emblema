# Remanente: advertencia y vínculo del Maestro de obras

10/12/2026. Decisión explícita del creador: mantener por ahora el nombre **Maestro de obras**; agredir al remanente impide que se una durante el acto y debe advertirse antes de confirmar. También aprobó usar el defensor provisional ya propuesto para que la elección desemboque en un combate real.

## Probar

Abrir `Jugar_Proyecto_Emblema.cmd` → Continuar. En la Cámara del remanente, después de aceptar **Los olvidados de la veta**, hablar con el representante mediante E.

1. **Escuchar al remanente** conserva la vía pacífica y sus condiciones actuales.
2. **Atacar al remanente** primero muestra la advertencia del Maestro. Leerla no cambia la relación ni inicia combate.
3. La confirmación explica la pérdida de compañía durante este acto, del diálogo pacífico y del permiso comercial. **No atacar** está enfocado por defecto y Escape también cancela. Solo pulsar **Confirmar ataque** compromete la agresión.
4. Confirmar inicia el combate/arena normales contra el **Defensor del remanente**. La ruptura se guarda al confirmar: retirarse, perder o continuar la partida no la deshace. Si ya estaba incorporado, deja de viajar con nosotros. Un respaldo público posterior no restaura la invitación.
5. Tras retirarse se puede volver a enfrentar al defensor con E, sin repetir una decisión ya comprometida. Continuar no inicia otro combate automáticamente. Vencerlo lo retira una sola vez y permite seguir reuniendo pruebas y entregar el encargo al jefe. La historia y el ascenso no se bloquean por perder ese acompañante.

La causa queda visible en Tab → Compañeros. Los guardados anteriores con hostilidad reconocen la misma condición; los pacíficos conservan la compañía y la invitación. No se modifican inventario, clase o recompensas anteriores.

## Datos aprobados de prueba

Recurso `nucleo/combate/defensor_remanente_prueba.tres`: nivel 2, 14 PV, Fuerza 10, Agilidad 8, armadura 1, dado d4 y daño fijo 0. Son magnitudes provisionales editables. Patrón inicial de prueba: Guardia, Golpe, Golpe; usa el motor y las reglas actuales. Retirada permitida. Sin botín ni EXP de victoria adicionales: su experiencia forma parte de la entrega del encargo.

Se reutiliza el minero caprino existente como representante y figura de arena. El modelo específico del remanente sigue pendiente; no se presenta como arte final. La misma figura visible del representante sirve para interactuar en exploración, sin dos cuerpos superpuestos. La copia que alimenta la arena está oculta y sin física/detección automática; nunca inicia un ataque por proximidad.

## Archivos

- `mundo/riscabruna/crisis_minera.gd`: advertencia y confirmación editables, secuencia única de agresión, combate y victoria persistente.
- `personajes/portavoz_del_remanente.gd`: menú de escucha/agresión y reintento del defensor pendiente, sin restaurar la conversación pacífica.
- `personajes/defensor_del_remanente.tscn`: adaptación pequeña del combatiente existente, sin duplicar el motor.
- `mundo/riscabruna/reconstruccion_de_la_ciudad.gd`: regla activada, vínculo roto persistente, exclusión de invitación y presencia del Maestro en el refugio.
- `personajes/constructor_de_riscabruna.gd` e `interfaz/menu_de_pausa.gd`: explicación posterior y memoria de la decisión.
- `herramientas/prueba_agresion_al_remanente.gd`: elección, cancelación, retirada, combate/victoria reales, dos cargas y continuidad. `captura_advertencia_del_remanente.gd`: capturas de la aventura fuera de pantalla.

## Verificación

41 comprobaciones de agresión, cancelación segura, retirada, combate/victoria, continuidad y dos cargas reales, más 6 de decisión pública/invitación pacífica: todas sin fallos. Movimiento/cámara/agua y encargo base completos; ENCARGO_V2_FINAL true. Tres capturas de juego revisadas, sin depurador visible.

Registros, perfiles aislados y capturas bajo `Codex/RemanenteYMaestro`; la partida personal permanece intacta. Regresión de la decisión pública y la invitación pacífica, movimiento/agua y encargo inicial. Importación y lanzador habitual verificados. Sin abrir editor/depurador visible, añadir assets externos, modificar el Documento Maestro o publicar a GitHub.

Capturas reales en `arte_diseno/remanente_y_maestro`: advertencia, confirmación y combate actual.
