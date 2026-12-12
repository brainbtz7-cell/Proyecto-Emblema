# Cumbre, Serrabeak y Tableta · cierre jugable del Acto 1

## Estado · 10/12/2026

Integrado en `mundo/salbruma/salbruma.tscn`, mediante el controlador `Riscabruna/CierreDelActo`. Sustituye el estado de base aislada del commit `8d1e6fd`. Las seis decisiones pendientes fueron confirmadas por el creador: Bardo testigo sin reclutamiento obligatorio; Estribos para nuevas partidas conservando capacidades históricas; piedad solo en la cuarta inmovilización; ficha y guion provisionales editables; premios sin receta/atributo inventados; quince acciones rivales con respuesta al último mecanismo.

## Cómo probarlo

1. Abrir el juego con `Jugar_Proyecto_Emblema.cmd` y Continuar. No hace falta reiniciar la partida.
2. Completar los catorce encargos de Riscabruna y presentar la verdad. La misión dorada «La piedad es tu mayor aliado» anuncia el ascenso.
3. Volver al Nidal Herido por la ruta minera. El nuevo desvío del lado sur conduce a la Cumbre; conserva el fundido y el regreso al Nidal.
4. Pedir ayuda con **E** en cada uno de los tres anclajes, en orden. El jefe caprino real sale temporalmente de la ciudad e instala pasarelas transitables. Se conserva el estado al guardar; no se necesita doble salto para llegar por primera vez.
5. Cruzar a la meseta y acercarse a Serrabeak. El aviso explica la carga, el mecanismo y la alternativa de retirar el anclaje. Se puede volver a preparar antes de aceptar.
6. Tras cualquiera de las dos resoluciones, acercarse a la Tableta y pulsar **E**. El Bardo es testigo aunque no haya sido reclutado; eso no cambia canciones ni bonos. La pregunta sobre el falso profeta es opcional.
7. La ceremonia entrega los Estribos del Risco, completa y entrega la misión dorada y presenta «Acto 1 completado». Elegir volver a Riscabruna con fundido o seguir explorando. Zona 2 queda como llamado de continuación; no se construyó un mapa nuevo ni se reveló a su personaje.

## Combate habitual y persistencia

El perfil opcional de `FichaRival` usa el motor, las seis variantes y el HUD existentes. No hay un segundo motor ni lógica por nombre mostrado. Ciclo: hostigamiento débil, preparación no interrumpible, carga potente y mecanismo automático del guía, presentado junto a su cuerda fuera del espacio de duelo. Defensa y barreras mantienen su efecto.

Las inmovilizaciones ocurren después de las acciones rivales 3/6/9/12/15. El HUD muestra la ronda que acaba de activar el mecanismo durante su respuesta (12, no 13, al ofrecer piedad). El siguiente ataque tiene acierto garantizado; no se añade daño ni un crítico gratuito. Se conserva el crítico que corresponda a un 20 natural. Ceder la principal para otra acción deja pasar la ventana de inmovilización; no permite acumular turnos de curación con el rival paralizado.

Tras liberarse queda como máximo un obstáculo. Despejarlo consume la principal; la magia a distancia puede ignorarlo. Curación, preparación, defensa, posturas y recursos de clase siguen funcionando. La cuarta inmovilización permite «Retirar el anclaje». La quinta ofrece el último golpe certero, sin otra oportunidad de piedad. No existe una acción rival 16.

Retirada, derrota, reintento y retorno usan la interfaz habitual. Ganar vuelve automáticamente a la exploración. El rival es único y no está asociado a un temporizador de fauna. Guardar/revisitar no duplica EXP ni premios. En la vía pacífica sigue vivo, apartado y sin el anclaje; en la otra desaparece y no reaparece al cargar. La ruta hostil al remanente conserva el cierre, pero no restaura la compañía del Maestro de obras.

Guardado independiente de pasos instalados, desenlace, fase de visión y cierre. Se normalizan los índices numéricos del JSON para restaurar correctamente las pasarelas. El jefe deja de ser guía al terminar o salir de la región. Es la misma identidad de Riscabruna, no otro NPC.

## Estribos, testigos y premios

- Partida nueva de la aventura: doble salto inicialmente desactivado. El primer ascenso se resuelve con el guía.
- Partidas anteriores: restauran su bandera existente; las que no la contienen conservan el doble salto histórico. No se les quita una capacidad para forzar el recorrido.
- Estribos: mejora permanente y objeto clave, sin ocupar cabeza/torso/brazos/cola. También los reciben las partidas históricas al cerrar el acto.
- Piedad: objeto clave «Lágrimas»; muerte: «Recursos de Serrabeak». Son recibos únicos excluyentes. No se inventaron ingredientes específicos, receta, economía ni consumible permanente.
- Bardo: copia visual temporal del modelo actualmente instalado, sin reclutamiento forzado ni bono nuevo. El jefe se inclina durante la ceremonia y vuelve a su ciudad. La Voz se presenta públicamente solo en esta escena; el resto mantiene la presentación privada.
- La Tableta está incrustada y no contiene una inscripción inventada. Su interpretación visual/inscripción definitivas y el arte de Serrabeak siguen siendo revisables.

## Salida de Albor hacia Riscabruna

El paso es **Praderas de Piedra → Paso de los Vientos**. La salida norte se prolongó desde la coordenada de diseño Z −161 hasta −187, dejando un sendero propio entre el pueblo y el fundido. Tiene suelo físico continuo, bordes rocosos, vegetación anterior apartada de la circulación, vista de praderas y guardia al frente del control. El portal exterior y el punto de retorno también se alejaron de la vista urbana.

El guardia bloquea físicamente el ancho del sendero mientras faltan encargos de Albor, incluso con doble salto. Su diálogo orienta al tablón. Al completar la cadena, se aparta, abre la barrera y habilita el viaje existente. No se agregaron misiones ni se cambiaron requisitos. Las partidas guardadas en el acceso anterior continúan sobre el sendero; la distribución de casas y servicios no cambia.

## Valores editables y balance provisional

**Actualización 12/12/2026:** las mediciones de esta sección son históricas y quedan reemplazadas por [BALANCE_Y_PROGRESION_ACTO_1.md](BALANCE_Y_PROGRESION_ACTO_1.md). Se corrigió el banco (elección inválida del Asesino, pasivas omitidas) y se calibraron recursos de las clases, conservando la ficha y mecánica del jefe. En la referencia vigente, las seis medianas ofensivas están entre 9 y 12 rondas; las alternativas más defensivas siguen requiriendo revisión al jugar.

`nucleo/combate/serrabeak_prueba.tres`: nivel 3, 75 PV, Fuerza 12, Agilidad 5, defensa base 11, armadura 1, d4 + 1 antes del modificador de Fuerza, precisión 0. Piso de acierto base propio de este jefe: 90 %. Hostigamiento ×0,45; carga ×1,5. Jefe excluido del ajuste de ritmo de enemigos comunes.

Medición con dados aleatorios reales, 100 semillas por variante y estrategia: **1.200 enfrentamientos**. Personajes N3 con cuatro piezas de +1 Defensa, sin Bardo; configuraciones ofensivas elegidas en la herramienta. Las cifras son del banco de simulación, no una prueba manual de cada combinación.

| Variante | Victorias ofensivas/100 | Mediana de rondas entre victorias | Piedad/100 |
|---|---:|---:|---:|
| Especialista | 99 | 12 | 100 |
| Bárbaro | 69 | 14 | 100 |
| Muro | 96 | 15 | 100 |
| Asedio | 100 | 8 | 100 |
| Duelista | 100 | 8 | 100 |
| Asesino | 100 | 8 | 100 |

**Límite material:** todavía no se alcanza uniformemente el objetivo ofensivo de 9–12 rondas. Bárbaro se acerca más al límite y varias variantes ya calibradas del juego terminan antes. Se conservó el kit actual de cada clase; no se maquilló el resultado con PV variables por clase ni una invulnerabilidad temporal inventada. Las magnitudes del jefe siguen provisionales para corregir tras jugar. Todas las muestras de estrategia pacífica llegaron a su resolución en la ronda 12; no es una garantía para cualquier elección/equipo real.

## Verificación

410 comprobaciones específicas y de regresión sin fallos: cierre pacífico/cargas reales (43); muerte, retirada, derrota, reintento y retorno/carga (20); control físico de Praderas y ambos viajes (6); ciclos (25); pasarelas/modelo/JSON (12); interfaz y exclusión del rival del decorado (11); combate existente y seis variantes (293).

Movimiento/cámara/agua y encargo base completados; `ENCARGO_V2_FINAL: true`. Importación y menú habitual comprobados sin errores de scripts/recursos. Capturas reales fuera de pantalla de la salida, el ascenso, la arena y la manifestación. Los flujos narrativos preparan sus encargos previos y, para aislar el desenlace de la calibración, usan dados/último PV controlados donde lo indican sus comentarios. No equivalen a jugar todo Salbruma desde cero. QA-03 de avisos ObjectDB en algunos cierres históricos no se da por resuelta.

Herramientas nuevas: `prueba_cierre_del_acto.gd`, `prueba_muerte_y_retorno_cumbre.gd`, `prueba_acceso_praderas.gd`, `medir_serrabeak.gd`, `captura_cierre_integrado.gd`. Evidencia: `Codex/CierreActoIntegrado20261210` fuera del repositorio. Ejecutar siempre con perfil temporal.

## Archivos principales

- `mundo/cumbre/cierre_del_acto.gd`, `paraje_de_cumbre.gd`, `vision_tableta.json`: secuencia, recortes, guía, testigos y restauración.
- `mundo/riscabruna/riscabruna.gd`, `reconstruccion_de_la_ciudad.gd`: conexión al Nidal y permiso para desplazar al jefe real.
- `mundo/albor/salida_a_praderas.gd`, `albor.gd`: camino, guardia, fondo y puntos de viaje.
- `mundo/salbruma/salbruma.gd`, `jugador/jugador.gd`: capacidad inicial de la aventura y compatibilidad histórica.
- `nucleo/combate/serrabeak_prueba.tres`, `encuentro_ciclico.gd`, `motor_de_combate.gd`: perfil, ventanas y críticos naturales.
- `interfaz/arena_de_combate.gd`, `entorno_de_combate.gd`, `combate_de_prueba.gd`, `dialogo.gd`, `mapa_de_salbruma.gd`: guía de arena, exclusión del rival original, nombre largo, manifestación pública y orientación.
- `objetos/llaves/{estribos_del_risco,lagrimas_cumbre,recursos_serrabeak}.tres`, `encargos/la_voz_piedad.tres`: premios e indicación de cierre.
- Fuente/generador/GLB propios de Serrabeak: unión del tobillo al pie; no se alteran los demás modelos.

No se abrió el debugger ni el editor visible, no se modificó el Documento Maestro, no se instalaron assets o paquetes externos y no se subió a GitHub.
