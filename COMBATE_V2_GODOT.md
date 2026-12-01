# Primer frente Godot: duelo Especialista / Uscita

19 de noviembre de 2026. Base: brainbtz7-cell/Proyecto-Emblema, main d95e8a516a9c73ebf24b3e3a0e1b45018f571ded.

La instrucción más reciente elige Godot y la exploración 3D de este repositorio. Las reglas del duelo ya acordadas sustituyen las reglas provisionales anteriores para el encuentro con Uscita. El prototipo Unity queda conservado como antecedente.

## Abrir y jugar

Importar project.godot con Godot 4.7.2. F5 abre Salbruma. WASD/flechas, Shift para correr, Espacio para saltar, ratón para cámara, E cerca del Uscita para decidir cazarlo. Se puede pasar de largo.

El Uscita actúa primero por Agilidad. En el turno propio:
- 1 o Atacar: acción principal.
- 2 o Guardia: acción principal, +2 Defensa hasta el siguiente turno propio.
- 3: Insignia del Guerrero; preparación adicional del siguiente intento básico, +2 daño de prueba.
- 4: Punta de Palanca; preparación adicional, +2 Ataque de prueba.
- Solo una preparación por turno; se puede atacar o cubrirse después.
- Ficha abre Estadísticas, Equipo y Pasivas. El «i», I o clic derecho sobre la tarjeta/figura del Uscita inspeccionan al rival.
- En Victoria o Derrota aparecen Reintentar y Volver al sendero.

En esta prueba las teclas 3/4 reutilizan las acciones de entrada existentes; no cambian project.godot. En los otros combates provisionales del mockup siguen significando Preparar y Huir.

Al ganar y volver se conservan los PV restantes en la instancia del jugador, sin mover los cuerpos del sendero. El Uscita se retira por la lógica existente. La fauna conserva la reposición del mockup al regresar al poblado; no se añadió un sistema de reaparición. Al perder se puede reintentar con los PV de entrada del encuentro; las consecuencias generales de derrota siguen pendientes. No hay guardado en disco nuevo.

## Vista 3D

Una arena de presentación con mundo 3D propio muestra duplicados de los modelos actuales. Portavoz: X negativo / Z positivo (suroeste); Uscita: X positivo / Z negativo (noreste). La proyección se comprobó: propio abajo/izquierda, rival arriba/derecha. No se modifican las posiciones de exploración para componer el duelo.

El nodo Arena de interfaz/combate.tscn expone posiciones, cámara y tamaño del píxel en el Inspector. La copia del Portavoz equipa la lanza de guerra a dos manos cuando la ficha indica war_spear. La estocada muestra el resultado al llegar al rival. El motor calcula el daño antes y la animación señala cuándo se muestra.

El fondo contextual reutiliza el terreno, agua, vegetación y construcciones del lugar real del encuentro; sustituyó la plataforma genérica. Ver LAYOUT_Y_ENTORNOS.md. La figura encapuchada del colega sigue siendo un marcador: este cambio no cierra el diseño anatómico, la cola, la indumentaria ni el arte final del Klaimyr. El nombre de la insignia sigue siendo funcional.

## Reglas y valores

nucleo/combate/combate_jugable_config.json es la copia íntegra de los datos v2 ya utilizados en Unity. Regla: D20 ofensivo y defensivo ocultos; atributo ofensivo completo; Defensa base 10 más entrenamiento/equipo/estados; empate defensivo; natural ofensivo 1 falla y 20 es crítico de daño máximo incluso ante 20 defensivo; daño independiente de la diferencia entre D20.

Especialista nivel 2: 27 PV, Ataque 16, Defensa 12, Guardia 14, daño 3–8. Uscita nivel 1: 12 PV, Ataque 12, Defensa 10, daño 2–4. Solo se equipa la pieza +1 del tutorial. No se concede el resto del plan de armadura ni misiones nuevas.

CD2: activada en turno propio 1, bloqueada en 2/3 y disponible en 4. Guardar una preparación con Guardia y combinarla en otro turno está permitido; no se acumulan copias. Ambas se consumen en el siguiente intento, aunque falle. Ventaja/Desventaja eligen mayor/menor de dos dados, sin sumar dados ni acumular fuentes, y se cancelan por lado independientemente.

Magnitudes de arma/fauna, entrenamiento Nivel−1, iniciativa fija por Agilidad, empate defensivo y combinación de preparaciones son convenciones de prueba documentadas, no una consolidación de canon. Datos numéricos en JSON; convenciones en nucleo/combate/reglas_especialista.tres. El motor reconoce preparaciones por su tipo; no convierte futuras posturas/canalizaciones automáticamente en acciones instantáneas.

El motor tiene RNG inyectable para regresiones. Los dados no se muestran en el HUD. La ficha desglosa atributos efectivos, equipo, Ataque/Defensa y disponibilidad por turnos propios. No se implementó penetración sin coeficiente definido ni el catálogo general de estados.

## Alcance y convivencia

Se adaptó el duelo acordado, Especialista/Uscita. Los asaltantes, el capitán y el lagarto mantienen el combate previo en combate_legacy.tscn, aislado, hasta disponer de sus fichas/reglas equivalentes. No se inventaron estadísticas v2 para ellos. Tampoco se migraron todavía las etapas aisladas por SubZona a este mapa continuo del colega.

No se cambiaron los encargos, diálogos, manadas, movimiento, modelos, mapa ni terreno. El jugador se inicializa como nivel 2 y conserva PV durante su instancia. La transición a la arena bloquea la exploración mediante el contrato existente de Interfaz.ocupada(). La lógica existente otorga el progreso del encargo solo con victoria y cuando el encargo lo necesita; no se otorgan recompensas nuevas.

El Documento Maestro mencionado por el colega está fuera del repositorio y no está disponible en esta máquina. Esta entrega usa las decisiones explícitas recientes y los datos v2 existentes; no afirma validar ni cambiar el canon general.

## Comprobaciones

- Importación del proyecto con Godot 4.7.2: sin errores ni avisos.
- herramientas/prueba_combate_v2.gd: 32 comprobaciones deterministas, 0 fallos; fórmulas, naturales, Guardia, preparación/principal, CD 1–4, combinación, Ventaja/Desventaja, armadura, victoria, derrota, reintento y ausencia de límite de 15 rondas.
- herramientas/prueba_arena_v2.gd: escena real de Salbruma, movimiento, neutralidad, encuadre por proyección, botones dentro del área visible, preparación/principal, victoria, PV restantes, retiro de Uscita, retorno, derrota y reintento.
- Prueba gráfica tanto con Compatibility/OpenGL como con el Forward+/Vulkan original.
- herramientas/captura.gd modo prueba: movimiento, salto, doble salto de la isla, cámara, rocas y retorno desde agua.
- modo encargo actualizado para v2: caza sin encargo, aceptación, siete victorias con un lomo cada una, cierre duplicado sin duplicar progreso y entrega. Los dados deterministas en esa prueba aíslan el flujo de misión, no evalúan balance.

Las capturas incluyen partidas con RNG controlado para reproducir victoria/derrota; la de derrota reduce los PV solo en memoria para ese caso. El juego normal usa RNG real. No se probó mando físico ni exportación a otra máquina. Los modos antiguos que inspeccionan internamente la UI de otros combates pueden necesitar actualización al ampliar la migración.

Cambios principales: motor/datos/reglas en nucleo/combate; interfaz/arena_de_combate.gd, interfaz/combate.tscn e interfaz/combate_de_prueba.gd; copias legacy; PV y nivel inicial en jugador/jugador.gd; scripts de prueba y documentación. project.godot y las escenas grandes de mundo no se modificaron.

Trabajo en rama local codex/combate-v2-arena-3d. Sin push, merge ni modificaciones al repositorio remoto.


## Animaciones del Guerrero Especialista

La ficha de Bajíos define la lanza de guerra a dos manos. En el duelo, el Portavoz empuña esa arma en ambas manos. En exploración se ve el tridente del modelo.

- **Ataque básico.** Retira el asta, se desliza hacia el rival, estoca y vuelve a su marca.
- **Insignia del Guerrero.** Se afianza con el asta retraída. El siguiente básico tiene una carga más marcada y un empuje perforante.
- **Punta de Palanca.** Baja el agarre y la punta para la estocada siguiente.
- **Insignia + Punta.** Si las dos preparaciones están activas, el ataque combina la carga marcada con la estocada baja.
- **Guardia.** Cubre el frente con el asta y vuelve a la postura preparada al recuperar el turno, si corresponde.

Los agarres, los ángulos y los tiempos son decisiones de animación de esta implementación. La ficha de la maqueta distingue Postura Escorpión, Guardia de Asta y Estocada de Contención como elecciones alternativas. El kit anterior del Guerrero pesado con tridente pertenece a otro prototipo. El catálogo visual de las fichas vigentes se prueba en la escena de ensayo descrita abajo.

## Ensayo con las fichas vigentes del Guerrero

Fuentes: Documento Maestro v66, sección de clases, y Progresión y Clases v16, sección 10. Abrir herramientas/ensayo_del_guerrero.tscn en Godot y presionar F6. Elegir arma, secuencia y Reproducir. Mandoble y hacha seleccionan Bárbaro; lanza y tridente seleccionan Especialista. La escena usa el modelo 3D del Portavoz y un blanco de práctica.

La muestra incluye las activas de niveles 2 y 4, las pasivas de nivel 3 representadas mediante los gestos que refuerzan, las posturas descritas y el básico inmediato de insignia de nivel 10. El ritmo, las poses y las mallas de equipo son decisiones visuales provisionales. La demostración de un efecto condicional presupone que se cumplió su condición. Las fichas dejan abiertos los abanicos desde nivel 5, los valores correspondientes y el detalle de las mejoras intermedias de insignia.

El duelo jugable de Bajíos conserva la configuración v2, incluidos sus turnos y su equipo de lanza de guerra. La escena de ensayo sirve para evaluar armas y gestos de alternativas antes de sumarlas al combate. Se verificaron 68 combinaciones de arma y secuencia en la muestra, y las pruebas de la lanza en Bajíos.

El mandoble usa un tajo lateral con rotación del torso. El hacha ejecuta un golpe descendente con el filo por delante. Ambos se acercan antes del golpe y completan el arco después del impacto. Los ataques dobles alternan el lado de carga. El tridente tiene un empuje con más carga y balanceo de torso que la estocada de la lanza.


## Retorno, reposición y nombres aprobados · 23/11/2026

Pedido actual: al ganar, terminar la animación y volver automáticamente a la aventura. Ya no se muestra Volver al sendero ni Reintentar en la victoria. El adaptador v2 y los encuentros anteriores comparten la programación de retorno; registra el premio una sola vez y emite terminado una vez. La breve pausa visual de victoria es editable en pausa_de_victoria (0,45 s por defecto). Se cierra cualquier ficha abierta al resolver la victoria para no exigir confirmación. Las opciones de derrota mantienen su comportamiento previo.

El enemigo derrotado se oculta y se retira al regresar al mundo. Las manadas registran sus puntos vacíos y los guardan como bajas por escena; entrar al pueblo o continuar ya no las repone. Descansar en cualquiera de las dos posadas cura y repone la fauna y los enemigos comunes de las manadas. También se puede descansar con toda la vida; cancelar no cambia vida ni población. No se resucitan personajes únicos de misiones entregadas. La EXP mantiene sus claves de aparición y reducciones por reaparición.

Nombres aprobados expresamente por el creador: **Estocada** (Especialista) y **Tajo descendente** (Bárbaro). Sustituyen la etiqueta funcional Insignia del Guerrero en el botón, fichas, configuración base y ensayo. Son exportados en kit_guerrero_prueba.tres a través de KitGuerrero para futuras ediciones. No cambian los IDs, costes ni efectos de las habilidades.

Compatibilidad: el registro opcional de bajas se añade al sistema existente de persistentes, sin cambiar la versión del guardado. Una partida antigua sin esos registros inicia sus poblaciones como antes; no se deducen muertes históricas a partir de la EXP. Las nuevas bajas permanecen ausentes tras guardar/continuar hasta descansar. Las pruebas usan archivos propios y no editan la partida personal.

Prueba reproducible: herramientas/prueba_ciclo_combate_descanso.gd, con carpeta opcional de capturas. Comprueba el ciclo en fauna y asaltante, ambos nombres en HUD real, cancelación, vida completa, persistencia y ausencia de duplicados. Capturas: ../CapturasCicloCombateDescanso. Las pruebas de HUD/arena/captura/intriga se adaptan al retorno automático sin pulsar el botón anterior.


## Guerrero N3 · 23/11/2026

Motor v2 con las cuatro pasivas del apartado 10.4 de PC v16: Furia Ascendente, Piel de Guerra, Presión de Palanca y Línea Inmóvil. Elección persistente por estilo desde I → Pasivas, confirmación/cancelación, bloqueo antes de N3, autoguardado y descripción en ficha. No ocupa casilla activa ni convierte ataques de habilidad en básicos. Solo aplica la del estilo activo; los bonos transitorios reinician por encuentro. Presión = 1 punto editable y Línea = único +1 pendiente, aprobados por el creador.

La tarjeta del jugador crece hacia arriba cuando se añaden estados para conservarse en pantalla. Las pasivas no se duplicaron en legacy: humanos pendientes de COM-01. Esta limitación aparece en la selección. Reglas, matices y validación en GUERRERO_NIVEL_3.md; fuente ajustable pasivas_guerrero_nivel_3.tres. Sin cambios a escenas grandes ni project.godot.


## Ayudas y arsenal aprendido · 24/11/2026

Las opciones del instructor y las pasivas tienen descripciones al pasar el mouse. BotonConAyuda limita su ancho para mantenerlas dentro de la ventana. Atacar y las técnicas ofensivas muestran la probabilidad del primer impacto. MotorDeCombate comparte el cálculo de modificadores entre la vista previa y la resolución: Ataque/Defensa, armadura, Guardia, penetración, ventajas/desventajas, pasivas, 1, 20 y empates. La consulta enumera los resultados del d20, no usa RNG ni consume estados. El panel anterior calcula su propia probabilidad (75 % normal y 100 % certero con sus reglas actuales), sin fingir usar reglas v2.

El inventario permite activar un estilo aprendido al equipar su arma, después de confirmar su técnica con el instructor. La clase sigue fija. Se guardan listas opcionales de estilos aprendidos y confirmados y se recupera la técnica/pasiva de cada uno. Los valores de armas y el préstamo gratuito conservan su carácter provisional. Detalles de migración en REVISION_JUGABILIDAD_JUNCO.md.


## Asaltantes comunes y emboscada · 30/11/2026

Ficha provisional aprobada por el creador y activada en el prefab común: N1/16 PV/F12/A8/armadura 1/1d4+1. Los siete diseños comparten números editables y reciben el kit y la pasiva del Guerrero mediante el mismo motor. Patrón golpe → carga → embestida → guardia; carga con Ventaja e interrupción según v2, sin multiplicador legacy. Nombres/gestos de puños, espada y tridente por modelo, sin inferir estadísticas del arte.

Se conserva retirada gratuita para estos rivales, configurable por ficha, con botón disponible en turno propio; autoguarda los PV restantes sin EXP/derrota de enemigo/avance. La arena comparte su cierre y restaura la cámara original. Fauna sin permiso de retirada conserva su interfaz. Capitán, sicario y profeta siguen legacy; capitán anula expresamente la ficha heredada, con 22 PV/7 daño/15 turnos. COM-01 parcial, no cerrado. Detalles y pruebas en ASALTANTES_V2.md.

## Ajuste de daño Uscita · 01/12/2026

El creador reduce en 1 el daño del Uscita: pasa de 2–4 a 1–3; crítico máximo 3. Cambio editable en enemy.weapon.flatDamage (0 → −1) del JSON de combate. Ataque, Defensa, iniciativa, vida y demás rivales conservados.

Verificado sin ventanas: motor 36/36 (incluye los tres resultados de daño y crítico del Uscita), kit 36/36, importación sin ERROR/WARNING, movimiento/cámara/agua y encargo Uscita completo con ocho combates/entrega, salida 0 y ENCARGO_V2_FINAL: true. El encargo conserva el aviso headless heredado de cuatro ObjectDB al cerrar (QA-03). Registros ../AjusteUscita. Sin tocar partida personal ni remoto.
