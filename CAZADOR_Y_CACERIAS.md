# Explorador · Cazador · 13/12/2026

**Temporización vigente · 13/12/2026:** Sangrado de Desgarradora daña y consume duración al cierre de ronda, después de ambas acciones y por Iniciativa del causante. Una baja cancela pendientes. Cifras y premios intactos; sustituye menciones históricas a activaciones del rival. Guía [CIERRE_DE_RONDA_Y_PASIVOS.md](CIERRE_DE_RONDA_Y_PASIVOS.md).

## Alcance aprobado e integración

El creador aprobó Disparo de Acecho, En la mira, Pulso y las tres flechas de cacería de la propuesta de esta conversación. Se integran en la aventura habitual y en **Nueva partida → Explorador → Cazador**; cuatro clases, ocho variantes. La clase y variante elegidas permanecen fijas. Continuar conserva el personaje existente: no lo convierte en Cazador ni le concede premios nuevos.

Base documental: Progresión y Clases v16, sección 13, y Maestro v66, 9.10/9.11: arco, Agilidad, Salud 15 +7,5 por nivel y mejoras cualitativas mediante misiones de clase. Prevalece la corrección posterior de **un único ejemplar especial por especie**, no siete bajas comunes. No se modifican los documentos fuente.

El arco original de geometría simple aparece en exploración y se reconstruye en la arena habitual usando las mismas referencias de manos. Disparo con tensado, cuerda que sigue la mano derecha, una flecha y regreso a reposo; no usa la animación de estocada de una lanza. El modelo del protagonista no se modifica. Inventario muestra Arco como arma de esta variante; HUD/Diario/Habilidades explican progreso y ayudas reales.

## Kit de ensayo

**Disparo de Acecho**, casilla 1 permanente: dispara inmediatamente, 1 B con +2 Ataque, CD2. Acertar deja **En la mira** durante el turno actual y el siguiente. El próximo intento de disparo añade +1 Ataque y consume la marca, incluso si falla. No requiere una preparación ni concede otra principal. La marca vencida no otorga ningún bono.

| Ejemplar | Condiciones y ubicación | Premio único |
| --- | --- | --- |
| Uscita especial | N2, avistar Uscita; Bajíos, claro al sur del sendero, X −2 / Z 35 | **Pulso del cazador**, pasiva: +25 % al daño del disparo que consume En la mira. Sin casilla activa. |
| Escarión especial | N2, Uscita vencido y avistar Escarión; norte de Marismas, X −81 / Z −64 | **Flecha perforante**, casilla 2: 1 B, ignora hasta 2 puntos de armadura, CD2. |
| Krabchio especial | N2, Uscita vencido y avistar Krabchio; este del Cayo, X 25 / Z −99 | **Disparo de repliegue**, casilla 3: 0,75 B; acierte o no, Ventaja defensiva frente al próximo intento rival hasta el siguiente turno propio, CD2. |
| Desgarracarnes especial | N3, Uscita vencido y avistar Desgarracarnes; Canteras, Terrazas activas y rotas, X −10 / Z 6 locales | **Flecha desgarradora**, casilla 4: 1 B; acertar aplica Sangrado de 1 PV durante dos activaciones rivales, renovable sin acumular, CD3. |

Escarión y Krabchio pueden cazarse en cualquier orden. Las tres técnicas se usan sin En la mira; si hay marca, aprovechan su precisión y Pulso aprendido. Subir de nivel permite acceder al desafío, pero no entrega su recompensa. Solo la victoria confirmada sobre el especial correcto la enseña y equipa para la próxima pelea. Tab → Diario separa pendientes/completadas e indica lugar/premio; I → Habilidades distingue pasiva y técnicas. El HUD de exploración muestra Cazador y cantidad de flechas, sin inventarle un compañero animal.

B es el daño del disparo básico. Pulso multiplica por **1,25** el daño de la técnica: Repliegue marcado equivale a 0,75 ×1,25 = 0,9375 B, no 1 B. Se redondea una vez antes del ajuste común por nivel; este ajuste también se aplica una sola vez. Sangrado no multiplica por nivel ni crítico y respeta inmunidades. Repliegue se consume al intentar el próximo ataque rival, aunque falle, o vence al iniciar el siguiente turno propio; no borra otras fuentes de Ventaja defensiva.

Las flechas físicas respetan los obstáculos del encuentro de Serrabeak. Su ventana de mecanismo puede garantizar impacto, conservando el dado ofensivo y sin forzar crítico. No se modifican su piedad, cargas o límites. Fallar, retirarse y perder no completan cacerías; una victoria especial puede contar para un encargo regional activo, sin EXP adicional de clase. Los especiales conservan sus fichas, rasgos, puntos y condición única, sin respawn ni Fichas Anómalas.

## Cifras editables y compatibilidad

Abrir `nucleo/combate/kit_cazador_prueba.tres` en el Inspector. Sus propiedades vienen de `kit_cazador.gd`: precisión del arco/insignia/marca, dado y fijo, factores/CD, duración de marca, Pulso, penetración, protección, Sangrado y rótulos. Valores iniciales de arma/atributos: d6 +4 fijo + modificador de Agilidad, precisión +4; F9/Ag13/Arc7/Res8/Elo8, sin escudo. Son cifras técnicas provisionales, no balance definitivo. Salud y atributo común N4 conservan sus reglas; no se inventan otras mejoras de nivel o pasivas elegibles.

`nucleo/cacerias/cazador/*.tres` expone objetivo, especie, nivel, requisito, premio, lugar y escena. Reutiliza los cuatro escenarios/modelos de desafíos del Domador, con un catálogo de recompensas propio. Sus posiciones iniciales coinciden; cada ficha sigue siendo editable. No renombrar las claves persistentes al recolocar animales.

`kit_explorador.gd` y `CaceriasDelExplorador` comparten la lógica de catálogo, requisitos, recibos y recompensas. KitDomador conserva sus cifras/órdenes. Recibos v4 incluyen variante; v2/v3 sin variante se interpretan como Domador, que era la única existente. No convierten Vínculo en Pulso ni viceversa. Guardar/continuar conserva los recibos, atributo y variante; no guarda marca o protección del combate. No añade EXP, premios de pueblos, inventario material o economía por inferencia.

El aspecto y tiempos del arco son provisionales y originales: editables en `efectos/arco_del_cazador.gd` y `gestos_cazador.gd`. No se descargan assets o paquetes. Los proyectiles no tienen colisión de exploración ni alteran el movimiento/cámara. La evaluación visual sobre el Portavoz real queda pendiente.

## Verificación y pendientes

**280 comprobaciones ligeras sin fallos ni errores/advertencias:** Cazador 56; controles/agarres/secuencia 20; núcleo Domador 29; órdenes Domador 38; motor v2 36; Guerrero N4 44; Duelista N2–4 57. Registros en `Codex/Cazador20261213`, APPDATA temporal. Ninguna prueba usa la partida habitual.

`prueba_cazador.gd` comprueba premios únicos, requisitos, JSON y compatibilidad, estados, CD, daño/precisión reales, piso Uscita, Sangrado, Repliegue, obstáculos/jefe, reinicio y valores editables. `prueba_cazador_presentacion.gd` usa el menú, controles, Diario y HUD reales con un actor mínimo, y brazos de puntos matemáticos para el arco. Una secuencia de menos de un segundo con un receptor simulado verifica una sola notificación de impacto y eliminación del proyectil. **No renderiza, captura ni carga el protagonista o la aventura.** No equivale a aprobación visual de anatomía/animación.

Preparada `herramientas/prueba_cazador_integrado.gd`, reutilizando el recorrido del Domador: cuatro apariciones, acceso/colisión, combates reales, premios, EXP, guardar/continuar y ausencia de respawn. **No ejecutada: requiere permiso previo**, igual que la revisión física pendiente del Domador, la evaluación gráfica y el balance estadístico. No se ejecutaron importaciones costosas o simulaciones numerosas. El criterio sigue siendo 1–3 turnos contra comunes inferiores y hasta cinco contra iguales, con jefes según su mecánica; no se declara medido para el nuevo kit.

No cambian `project.godot`, escenas grandes, terreno, misiones o mallas aprobadas. Se corrige además la lectura del nombre de un bono permanente en la ficha de combate para aceptar también el bono N4 del Guerrero sin campo `source`. Siguiente diseño pendiente: Mago, primero Bombardero y después Ilusionista, previa definición de armas/núcleos.
