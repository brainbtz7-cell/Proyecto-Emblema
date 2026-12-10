# Proyecto Emblema — pendientes contrastados con el juego

**Remanente · 10/12/2026:** la ficha provisional del defensor fue confirmada y su combate está integrado, con advertencia y ruptura de compañía del Maestro de obras antes de confirmar la agresión. Guía REMANENTE_Y_MAESTRO.md. Sus pendientes históricos inferiores quedan sustituidos; el puesto comercial y el modelo propio del remanente siguen pendientes.

**Actualización posterior · 10/12/2026:** Riscabruna ya integra catorce encargos, M7 y el constructor/La Voz; el HUD, reacciones y presentación también se ajustaron. Estado vigente, migración, datos editables y límites en [COHERENCIA_Y_RISCABRUNA_14.md](COHERENCIA_Y_RISCABRUNA_14.md). Los apartados siguientes conservan sus auditorías históricas; las indicaciones de siete encargos o distritos siempre abiertos ceden ante esta integración. Cumbre/Serrabeak/Tableta y capacidades propias del constructor siguen pendientes.

Actualizado: 2026-12-02 (reconocimiento y ramal del Bastión; otras filas conservan sus auditorías indicadas). Implementación revisada: Godot 4.7.2, rama codex/revision-github-2026-11-22, carpeta EmblemaGodot-Revision.

Este es el tablero de continuidad. “Definido” significa que hay diseño suficiente para implementar; “parcial” significa que existe una versión incompleta o provisional; “decisión” requiere definición del creador. Un pendiente documentado no autoriza a inventar sus cifras, recompensas, identidades o arte. No significa que todo este tablero se vaya a implementar en una sola entrega.

Fuentes rectoras: Documento Maestro v66 (M), Misiones y Escenarios (ME), Progresión y Clases v16 (PC), Guía de Escenarios e Interacciones Ambientales (GA). Contexto adicional: Biblia Visual (BV), Narrativa (N), Personajes actualizado (P), Razas y Naciones (RN), Sistemas Narrativos (SN), Lore/Geografía (LG), Biblia del Mundo v3 (BM), Roadmap (R). Las referencias técnicas de Bajíos son antecedentes que se adaptan al formato Godot aprobado.

La evidencia literal, con documento y párrafo, está en [Auditoría de fuentes](documentacion/AUDITORIA_PENDIENTES_FUENTES.md). Se revisaron los 12 documentos principales/contextuales y 4 referencias técnicas vigentes del ZIP recibido; se excluyó la carpeta de antecedentes históricos. El Maestro y las decisiones posteriores del creador prevalecen: no se reabre Abisal como nación jugable ni la secuencia antigua que postergaba la cueva hasta resolver todo el conflicto local.

## Cerrado en esta entrega

- [x] VIDA-01. Vida del personaje visible en exploración; los encuentros conservan sus barras de combate.
- [x] VIDA-02. Descanso gratuito de prueba en Puerto Junco y Puerto Albor, cancelable y con vida persistente.
- [x] EQ-01. Ranuras aprobadas: cabeza, torso, brazos y cola. Equipar, retirar, validar propiedad/nivel/clase y guardar por pieza.
- [x] EQ-02. Migrar la protección inicial sin perderla ni regalar otras piezas; la armadura afecta Defensa.
- [x] AGUA-01. Natación de superficie, animación, controles normales, salida por orillas bajas, ondas y guardado de la última tierra segura.
- [x] DOC-01. Contrastar documentación, registrar pendientes y separar decisiones de trabajo implementable.

Ya funcionaban: movimiento/cámara 3D, mapa grande, brújula, inventario básico, experiencia guardada, instructores con clase fija, técnicas de Guerrero de nivel 2, Uscita/Escarión/Krabchio en la ruta actual, encargos y arco de Albor prototipados. Esto no equivale a tener el contenido final completo.

## Desbloqueo de misiones · revisado el 23/11/2026

Revisión completada sobre los requisitos existentes. Se corrigieron los desbloqueos regionales incompletos, el reinicio en memoria y la presentación de ofertas/entregas. Matriz y compatibilidad en MISIONES_DESBLOQUEOS.md. No se eliminan encargos históricos ya iniciados ni se inventan completados retroactivos.

| ID | Estado | Pendiente y criterio de cierre | Fuente |
| --- | --- | --- | --- |
| MIS-01 | Cerrado | 369 comprobaciones de matriz nueva/cargada, aceptación, entrega, diario, globos y NPC. Exclamación para oferta, marca verde para entrega y puntos suspensivos para conversación. | ME; M 9.1 |
| MIS-02 | Cerrado en prototipo, incursión compactada | Lomos → defensas/cuero → siete exploradores en Junco → emboscada → sigilo/rescate y Capitán en una incursión. Encontrar al jefe activa La última marea; regreso y entregas conservan siete encargos/premios. Dos visitas sustituidas; estados históricos compatibles. | Decisión creador 03/12; BASTION_SIGILO.md |
| MIS-03 | Cerrado | Albor ofrece tres encargos tras entregar los siete de Junco; Dudas → Testigo → Echa luz → Rostro. Primera tanda e investigación completa probadas. | ME; M 9.7 |
| MIS-04 | Parcial | Doradas existentes exigen siete entregas y conservan anuncio único. Riscabruna ya es transitable; tercera dorada/cierre regional pendientes del bloque minero, Nidal y Cumbre. | M 9.1–9.3; ME |
| MIS-05 | Cerrado en ruta actual | Gruta y bote exigen aceptar su encargo, no solo desbloquearlo; recogibles, arena, siete caparazones (corrección creador 02/12), viaje y guardado parcial probados. El nado al Cayo sigue permitido. | ME; GA Sendero/Cayo |
| MIS-06 | Cerrado en prototipo | Continuidad de nota, víctima, testigos, guardias, líder, acompañamiento, desaparición y cierre probada. Se conserva la carga de avance y no se completan decisiones narrativas aún abiertas. | ME Albor |
| MIS-07 | Vía pacífica integrada | Siete encargos conectados, caza de Desgarracarnes, rescates, auxilio provisional, pruebas, título y anuncio de tercera dorada. Defensor/comercio del remanente pendientes. Guía físico y cumbre pendientes. | ME Riscabruna; ENCARGOS_RISCABRUNA.md |
| MIS-08 | Parcial | Corregir marcadores/entregas del mapa para que Albor no apunte a Junco y el Cayo no quede recortado. | Estado técnico; M/GA geografía |
| MIS-09 | Decisión | Nombres de líderes y zona del quinto encargo de Junco; identidad/afiliación del profeta y causa de su desaparición; diálogos y recompensas no fijados. | M 12.1; ME pendientes Zona1 |

## Equipo, salud, economía e inventario

| ID | Estado | Pendiente y criterio de cierre | Fuente |
| --- | --- | --- | --- |
| EQ-03 | Parcial | Primer conjunto completo obtenible: torso inicial, casco por Pesca bajo asedio, brazales del cofre de Marismas y cola por Equipo para sobrevivir. Entregas únicas, compatibilidad histórica, propiedad/equipar/guardado y +1 por pieza. Otras fuentes y probabilidades pendientes; no convertir objetos de misión en botín. Ver PRIMER_EQUIPO_SALBRUMA.md. | Pedido actual; M fauna/pendientes; decisión del creador |
| EQ-04 | Parcial | Puesto de Albor funcional tras cerrar El rostro del engaño: compra/venta del curativo existente, saldo, stock persistente, validación y autoguardado. Más mercaderías y puestos pendientes. Ver COMERCIO_ALBOR.md. | M 9.1/9.7; decisión creador |
| EQ-05 | Definido como servicio | Forja/crafteo con recetas, materiales, consumo atómico y entrega de la pieza; evitar duplicados al repetir una acción o recargar. | M origen/ciudades; ME origen; pedido actual |
| EQ-06 | Prueba parcial/decisión | Aprobados para prueba: 20 monedas por La última marea, curativo compra 5/venta 2, stock inicial 3 sin reposición automática. Economía final, otras fuentes, recursos/recetas/calidades y mejoras de equipo tras Albor siguen pendientes. Ver COMERCIO_ALBOR.md. | M 12.1; ME; decisión creador |
| EQ-07 | Cerrado en prototipo del Portavoz | Primer conjunto visible y desmontable en exploración, retrato y arena; montaje sobre el rig vigente y restauración desde las ranuras guardadas. Ropa base conservada. Arte provisional; acabado final y otros cuerpos pendientes. Ver EQUIPO_VISIBLE_PORTAVOZ.md y PRIMER_EQUIPO_SALBRUMA.md. | BV; autorización del creador 05/12 |
| EQ-08 | Base lista | Ampliar catálogo y obtención de armas manteniendo propiedad y familia permitida por estilo; enseñar estilos con instructores y mantener clase fija. | Decisiones del creador; PC |
| EQ-09 | Parcial | Consumible curativo e inventario funcional desde arbusto de Bajíos y roca de Marismas, con recibos independientes y persistencia. Prueba editable: 1 unidad/6 PV por hallazgo, solo exploración. Curativo también comprable/vendible en Albor; identidad y balance finales, otras fuentes y uso en combate pendientes. Ver EXPLORACION_MARISMAS.md y COMERCIO_ALBOR.md. | GA Bajíos/Marismas; M 12.1; aprobación del creador |
| EQ-10 | Decisión | Recompensas finales, rareza, límites de capacidad/apilado y comportamiento de objetos desconocidos o retirados del catálogo. La validación básica de guardado existe. | Economía pendiente; implementación |
| VIDA-03 | Decisión | Precio definitivo del descanso y otros servicios de posada. Por ahora el descanso gratuito está aprobado; no crear una economía implícita. | Pedido actual; M ciudades |
| VIDA-04 | Definido/parcial | Respec completo en posada de ciudad mayor a cambio de pago; conservar el aprendizaje de estilos y distinguir clase/estilo/carga de habilidades. | PC; M 9.10 |
| VIDA-05 | Parcial/decisión | Victoria ya retorna automáticamente; derrota mantiene sus opciones. Resolver derrota global, recuperación y retorno fuera del origen. El traslado a posada del origen sí está definido; no inferir castigos, pérdida de objetos o muerte permanente. | M 9.2; N |
| AGUA-02 | Decisión/escenario | Buceo, movimiento vertical y visibilidad submarina siguen abiertos. Aprobado acceso temporal al Bastión por fundido a cámaras transitables, sin añadir buceo. | GA Bastión; M/ME; decisión creador |
| AGUA-03 | Parcial | Pulir entrada/salida en todos los muelles, bordes y animaciones; validar límites acuáticos y cámara con los escenarios futuros. | Pedido actual; GA |

## Combate y progresión

| ID | Estado | Pendiente y criterio de cierre | Fuente |
| --- | --- | --- | --- |
| COM-01 | Parcial | Reconocimiento, emboscada, vigías de sigilo y Capitán usan v2. Emboscada consecutiva conservada; patrullas opcionales por descubrimiento y Capitán único al encontrar al jefe. Sin dos soldados forzados; ficha/límite 15 conservados. Sicario/Profeta migrados a v2 el 09/12, con retirada, clases actuales y cierre de Albor; fichas provisionales editables. Otros jefes/cierre del acto pendientes. | BASTION_SIGILO.md; decisión creador 03/12 |
| COM-02 | Implementado en v2 | Guerrero N3 por estilo y guardado; efectos, HUD/ficha y cifras confirmadas. Aplicado a comunes, emboscada y capitán; sicario/profeta dependen de COM-01. Escorpión es postura equipada desde N2, independiente de las activas. Ver CORRECCIONES_COSTA_Y_COMBATE.md. | PC Guerrero N3; corrección creador |
| COM-03 | Definido con cifras abiertas | Guerrero nivel 4: Buey, Martillo de la Manada, Cambio de Presa, Réplica Salvaje; Buey, Compás del Cazador, Fijar al Rival y Quebranto de Asta del Especialista. Llevar del ensayo a combate real. | PC Guerrero N4 |
| COM-04 | Parcial | Mejoras de insignia de cada nivel par; selección/desbloqueo de activas y pasivas por nivel y hasta cinco espacios activos; incremento de estadística en niveles 4 y 7. | PC; M 9.10 |
| COM-05 | Decisión | Completar activas/pasivas del Guerrero posteriores al nivel 4 y detalle intermedio de insignias aún no fijado. | M 12.1; PC |
| COM-06 | Parcial | Validar costes, CDs, acumulaciones, penetración, críticos, interrupciones y equilibrio entre lanza/tridente/mandoble/hacha, sin borrar las diferencias de animación. | PC; decisiones anteriores |
| COM-07 | Muro y Asedio N1–4 en v2 | Kits editables, armas/escudos, insignias, elecciones N2/N3/N4, atributo N4, HUD y guardado. Ritmo compartido por las cuatro variantes, 80.000 duelos simulados; cifras y límites en ASEDIO_Y_RITMO.md y CLASES_JUGABLES.md. Faltan balance regional/jefes, N5+, instructor de Clérigo, fórmulas finales de magia y migrar sicario/profeta. | PC Clérigo; decisiones creador 07–08/12 |
| COM-08 | Pícaro Duelista/Asesino jugables | Asesino N1–4 aprobado e implementado, Camuflaje gratuito antes de principal; ensayo editable en ASESINO_JUGABLE.md. Núcleo Duelista conserva abanicos/mejoras y Contrarréplica pendientes. N5+ y revisión de balance abiertos; no dar Pícaro por completo. | PC; M 9.10/12.1; decisiones creador 08/12 |
| COM-09 | Core definido/parcial | Domador: compañero pasivo sin turno/PV propios, avistamiento de especies, cacerías de siete y Vínculo dentro de la acción; cerrar habilidades/misiones posteriores. | PC Explorador |
| COM-10 | Decisión | Core y progresión del Cazador y Mago, abanicos pendientes del Pícaro y desarrollo superior del Clérigo. | M 12.1 |
| COM-11 | Seis opciones en aventura | Guerrero Especialista/Bárbaro, Clérigo Muro/Asedio y Pícaro Duelista/Asesino. Ingreso, equipo, insignia, elecciones y guardado compartidos; clase fija. Duelista es núcleo en prueba. Origen y demás clases pendientes. | Decisiones creador 07–08/12; CLASES_JUGABLES.md; ASESINO_JUGABLE.md |
| EXP-01 | Implementado, falta balance | Probar subida regional con 21 encargos, al menos 90 puntos de misiones en ruta prevista, farmeo marginal y ascenso alrededor del último tercio. | M 9.9; ME progresión |
| EXP-02 | Parcial | Ruta actual: bajas de manadas persistentes hasta descansar, claves de reaparición y EXP conservadas. Asegurar nivel objetivo, rival, reaparición y exclusión de premio doble en escenarios/encargos futuros. | M 9.9 |
| EXP-03 | Parcial | Pasiva N3 conectada al ascenso y a I, sin concesión automática. Faltan los hitos de activas/pasivas y estadísticas posteriores; no otorgar habilidades inventadas por alcanzar niveles altos. | M 9.10; PC |

## Exploración y contenido regional

El recorte Godot actual no implementa todavía las 16 SubZonas y 45 etapas completas. Las escenas Unity anteriores son antecedentes; su existencia no cuenta como implementación en Godot.

| ID | Estado | Pendiente y criterio de cierre | Fuente |
| --- | --- | --- | --- |
| MAP-01 | Parcial en Godot | Ramal Caleta (3), Campamento (1), Bastión (5) aislado con pasos bidireccionales, fundido, entradas/retornos y guardado. Rótulos físicos solo entre SubZonas. Resto del mundo continuo pendiente. | Decisión definitiva del creador; GA |
| MAP-02 | Parcial | Secreto de arbusto implementado en el recorte Godot: desvío en Z, raíces/tierra hundida, hueco y consumible ocultos hasta examinar; recoger, usar y guardar sin duplicados. Faltan separación en 3 etapas y distribución completa de planos. Ver EXPLORACION_BAJIOS.md. | GA; fichas técnicas Bajíos |
| MAP-03 | Parcial | Puerto Junco 3 etapas: asentamiento civil, servicios, defensas y desenlace; edificios y objetos finales pendientes. | M/ME/GA |
| MAP-04 | Parcial | Roca/consumible y cofre condicionado implementados en el recorte. Llave por entrega de Levanta las defensas; brazales +1 Defensa aprobados, ocultos hasta abrir. Recibos independientes, equipamiento, compatibilidad y guardado. Faltan separación en 3 etapas, composición y arte finales. Ver COFRE_MARISMAS.md. | ME/GA; decisión del creador |
| MAP-05 | Reservado para contenido propio | Caleta retirada del recorrido obligatorio por decisión del creador. Fuentes del greybox anterior conservadas; sus tres etapas del documento esperan contenido/composición, sin forzar caminata vacía al rescate. | GA; decisión creador 03/12 |
| MAP-06 | Reservado para contenido propio | Campamento fuera de la incursión; fuentes conservadas para cuando tenga contenido. Bote Junco–Bastión directo. | ME/GA; decisión creador 03/12 |
| MAP-07 | Compacto con sigilo jugable | Un recinto 52 × 32 m, dos patrullas/coberturas, detección y combate común; jefe/Capitán allí mismo y retorno. Sustituye cinco salas y segunda visita. Arte final y acceso submarino definitivos pendientes; no añade buceo. | BASTION_SIGILO.md; decisión creador 03/12 |
| MAP-08 | Parcial con pasaje incorporado | Gruta visitable por el encargo de Albor; su fondo conecta con Riscabruna tras las siete entregas de Albor y permite retornar. Decisión expresa del creador 03/12. División final de Faros, aspecto/objetivo/recompensa definitivos abiertos. | ME/GA; RISCABRUNA_Y_BARDO.md |
| MAP-09 | Parcial | Puerto Albor 4 etapas: sectores civiles, muelle, investigación y restauración del comercio. | ME/GA |
| MAP-10 | Parcial | Cayo de Salcristal 3 etapas: acceso en bote o nado, arena y siete caparazones; revisar bordes, rutas y geometría fuera del recorte. | ME/GA |
| MAP-11 | Conexión y Bardo implementados | Primer recorrido desde Albor, encuentro aprobado y acompañamiento persistente. Faltan las tres etapas completas, composición final y fauna de Praderas. | ME/GA; autorización creador |
| MAP-12 | Conexión incorporada | Tramo del Paso conectado a Riscabruna con fundido/retorno, tras siete entregas de Albor. Composición definitiva y señales ambientales del desfiladero pendientes; sin mecánica nueva de viento. | ME/GA; RISCABRUNA_Y_BARDO.md |
| MAP-13 | Ciudad transitable para revisión | Cuatro sectores aislados, siete vecinos caprinos, taberna con descanso y herrería propia. Comercio/forja y siete encargos con objetivos mineros siguen pendientes. Arquitectura y parecido de modelos revisables. | ME/GA; RISCABRUNA_Y_BARDO.md |
| MAP-14 | Parcial jugable | Canteras Escalonadas tiene tres etapas con inspección física, retornos y mapa local. Pendientes encargo del jefe, Desgarracarnes y revisión visual. | ME/GA y CIERRE_SALBRUMA.md |
| MAP-15 | Cuatro tramos jugables | Boca, rescate, Cámara del remanente y Veta conectadas. Auxilio/pruebas y retornos; revisión visual y rama de combate pendientes. | ME/GA; ENCARGOS_RISCABRUNA.md |
| MAP-16 | Investigación jugable | Nidal con rastros del anclaje/plumas/sujeciones anteriores a la cumbre. Inspección persistente y retorno. Arte y subida siguientes pendientes. | ME/GA; ENCARGOS_RISCABRUNA.md |
| MAP-17 | Definido/parcial de diseño | Cumbre de la Tableta 1 etapa, jefe, piedad, Tableta y continuación hacia Zona2. | ME/GA |
| MAP-18 | Decisión | Secretos o pasadizos adicionales: forma, ubicación, requisitos y premios; no generar botín o señales de facción por inferencia. | M 12.1; GA |
| MAP-19 | Disposición costera aceptada | El creador aceptó el rediseño costero el 03/12 y confirmó el pasaje de Gruta a Riscabruna tras Albor. Costa, siete Krabchio, cofres y rama hostil conservados. Ciudad/canciones en RISCABRUNA_Y_BARDO.md; relieve y revisión geográfica 2 del frente anterior se conservan. | Confirmación creador 03/12 |

## Fauna, Anómalos, acompañantes y jefe regional

| ID | Estado | Pendiente y criterio de cierre | Fuente |
| --- | --- | --- | --- |
| FAU-01 | Parcial | Revisar Uscita, Escarión y Krabchio: anatomía, escala, animación, conducta y balance. Los dos últimos son neutrales por decisión del creador; sus números siguen provisionales. | M fauna; decisiones actuales |
| FAU-02 | Desgarracarnes en Canteras | Seis ejemplares, ficha provisional aprobada y caza real. Praderas/Galerías, Escarión de las Profundidades y Serrabeak siguen pendientes. | M fauna; ENCARGOS_RISCABRUNA.md |
| FAU-03 | Definido, arte pendiente | Las cinco variantes visuales Anómalas canónicas, sustituyendo cambio de tono/cristales genéricos donde no correspondan. | M 4.3 |
| FAU-04 | Parcial | Conservar 0,25 % independiente por aparición; experiencia doble ya existe, faltan objetos ordinarios dobles y revisión de reposición persistente. | M 4.3 |
| FAU-05 | Decisión | Recurso ordinario específico de cada especie, probabilidades y nombre/uso final del objeto de Caparazones de la isla. | M 12.1; ME |
| FAU-06 | Decisión/base lista | Canje cada diez Fichas Anómalas por objeto que aumenta un atributo al azar; faltan objeto, presentación y reglas finales de intercambio. | M 4.3/12.1 |
| ACO-01 | Encuentro y dos canciones jugables | E, sueño/Marca, aceptar/posponer, seguimiento y reunión durante fundidos. Canciones excluyentes elegidas fuera del combate; +1 Iniciativa o +1 Ataque, editables y aprobados como prueba. Persisten y se aplican/muestran en ambos motores y porcentaje de acierto. Nombres propios, identidad narrativa y progresión pendientes. | M bardo; decisión creador 03/12; RISCABRUNA_Y_BARDO.md |
| ACO-02 | Definido como sistema | Acompañantes y acciones conjuntas sin añadir turnos/PV propios donde la ficha no los permita. | M/PC; SN |
| JEF-01 | Definido | Serrabeak: ciclos de 3 turnos, hostigamiento, carga no interrumpible y ataque mitigable; máximo 15 turnos. | M 3.12 |
| JEF-02 | Definido | Mecanismo del jefe caprino como evento, no unidad; inmovilizaciones 3/6/9/12/15; golpe certero sin multiplicador/crítico automático; máximo un obstáculo. | M 3.12 |
| JEF-03 | Definido | Turno 12: Retirar el anclaje sustituye al golpe y resuelve sin matar; ambas resoluciones permiten continuar. | M 3.12; ME |
| JEF-04 | Decisión/parcial | Premio distinto por matar/perdonar, Lágrimas/consumible de estadística, texto/imagen de Tableta y persona clave de Zona2. | M 12.1; GA |

## Origen, narrativa, mundo y arte

| ID | Estado | Pendiente y criterio de cierre | Fuente |
| --- | --- | --- | --- |
| ORI-01 | Definido/parcial de detalle | Origen Klaimyr: visión/nombre, confección, prueba sin compañeros, segunda visión, Antico, misión falsa, cueva/Marcado, derrota/Marca, posada, denuncia/expulsión y comienzo del Acto1 en nivel2 sin excedente. | M 9.2; ME origen |
| ORI-02 | Decisión | Diseños de Kharzun/Nazarak, guerrero del coliseo, materiales/enemigos iniciales, prueba de fe y bonificación, comunicación con Antico, salvación, autoridad y traslado. | ME pendientes origen |
| ORI-03 | Decisión/desarrollo | Orígenes propios de las otras naciones; clases iniciales y contexto cultural, sin copiar el origen Klaimyr a todas. | M; RN; N |
| NAR-01 | Decisión/desarrollo | Quince potenciales reclutables: tres por nación, condiciones, motivaciones, relaciones y destinos alternativos, no reclutamiento garantizado. | M 12.1; SN/R |
| NAR-02 | Decisión | Representación de humildad/arrogancia, confianza visible/oculta, decisiones significativas y comunicación de consecuencias. | SN pendientes |
| NAR-03 | Definido con casos abiertos | Intervenciones de La Voz, causalidad diferida y persistencia de no reclutados; desarrollar cadenas además del ejemplo del mendigo. | SN/N |
| NAR-04 | Decisión/desarrollo | Gobiernos, religiones, economías, arquitectura, clases, diplomacia y arcos completos de Klaimyr, Nerakai, Vaelith, Venyrix y Volthyr. | M 12.1; RN/R |
| NAR-05 | Decisión | Identidad de la entidad Volthyr; información del extranjero Vaelith; antagonista concreto Venyrix; resoluciones y consecuencias de cada arco. | M 12.1; N/R |
| NAR-06 | Decisión | Nombre de los Primeros/Primigenios, motivos de rebelión y Separación, capacidades del Marcado y qué sabía en cada etapa. | M 12.1; BM/P |
| NAR-07 | Decisión | Nombres/anatomía/cultura de aviarios costeros pacíficos y caprinos; destierro/remanente; desarrollo de razas bestiales de bosque, pradera y subsuelo. | M 12.1; RN |
| NAR-08 | Reservado/desarrollo futuro | Zonas2–8: misiones, escenarios y distribución interna; preservar las capas de revelaciones sobre Oriente, Leviatán, expediciones y Marca. | M; ME; LG |
| ART-01 | Parcial | Portavoz y doce bandidos tienen rigs/animación; hocicos acortados aprobados el 30/11. Mantener diferenciación, cola y materiales. Siguen pendientes retopología, UV, dedos, pesos/ropa y revisión de movimiento. | Decisiones del creador; BV; HOCICOS_KLAIMYR.md |
| ART-02 | Parcial | Diez diseños costeros y siete caprinos con modelos articulados integrados: jefe, tabernera, herrero, minero, mercader, artesano y aldeana. Fuentes/referencias conservadas; revisión de parecido y otros civiles pendientes. No confundir modelos integrados con economía/forja operativas. | M/BV/GA; RISCABRUNA_Y_BARDO.md; HABITANTES_ANIMADOS.md |
| ART-03 | Decisión/desarrollo | Aplicación exacta de la Marca de El Marcado, símbolos/emblemas y apariencia por cultura, sin reemplazar el símbolo aprobado. | BV/P |
| ART-05 | Anatomía confirmada; muestra Nerakai | Nerakai y Volthyr/Soberana Abisal sin piernas; otras naciones con adaptación bípeda. Colmillo Abisal tiene muestra Blender/GLB articulada y visor independiente, pendiente de revisión artística. Aún faltan selección de nación, guardado, agarres/equipo y las otras apariencias; no presentarlas como integradas. | Decisión creador 08/12; RAZAS_JUGABLES.md |
| ART-04 | Integración para revisión | Trece diseños vigentes; Portavoz predeterminado, siete diseños comunes en ocho puntos y capitán ocre 11. Diez rigs nuevos completan doce bandidos animados con espada/tridente/manos vacías; élite y otros jefes listos en galería, sin asignación de encuentros/ficha. Pulido de pesos/dedos/ropa y retopología pendientes. | Elección explícita del creador; VARIANTES_KLAIMYR_ANIMADAS.md |
| ART-05 | Parcial | Ambientación final de las etapas a partir de planos, con límites naturales, suelo legible y accesos despejados; importar solo assets autorizados y compatibles. | GA; fichas técnicas; pedidos previos |
| ART-06 | Parcial | Sonidos de natación, fauna, ataques, descanso y entorno; mantener los existentes hasta contar con reemplazos autorizados. | Presentación del prototipo; BV |
| ART-07 | Primera pasada cerrada | Definición, luz, contacto, suelo/agua, materiales de edificios y vegetación revisados. Seis vistas comparadas y rendimiento local orientativo. Modelos/ambientación finales siguen en ART-01/02/05. Ver MEJORA_GRAFICA_SALBRUMA.md. | Pedido del creador; presentación Godot aprobada |

## Verificación y continuidad técnica

| ID | Estado | Pendiente y criterio de cierre | Fuente |
| --- | --- | --- | --- |
| QA-01 | Parcial | Pruebas de misión nueva/cargada, premio único, inventario, equipamiento, progreso por nivel, secretos y transición de etapa. | Reglas del repositorio; frentes anteriores |
| QA-02 | Parcial | Validar mandos, foco y escalado del HUD/inventario, accesibilidad de textos y minimapa en resoluciones soportadas. | Controles actuales |
| QA-03 | Parcial | Revisar advertencias heredadas de objetos sin liberar al cerrar algunas herramientas headless; no confundirlas con compilación. | Estado técnico |
| QA-04 | Parcial | Hallazgo de Bajíos y consumibles persistentes verificados con partidas anteriores, premio pendiente y consumido, autoguardado y descanso. Continúan entradas de etapa, otros secretos, compras/recetas y decisiones narrativas al incorporarse; conservar compatibilidad y respaldo. | Guardado actual; próximos sistemas |
| QA-05 | Parcial | Mantener lanzadores y rutas de versión actual, importación sin errores, pruebas reproducibles y capturas después de cada bloque. | Pedidos del creador |
| QA-06 | Continuo | Actualizar este tablero, estado y registro de cambios al cerrar un frente; no modificar documentos maestros sin pedido. | Skill de continuidad; AGENTS |

## Orden de incorporación

1. Vida/descanso/ranuras/natación y sus pruebas — cerrado el 23/11/2026.
2. Desbloqueos y presentación de misiones de Junco/Albor — revisión cerrada el 23/11/2026; pendientes geográficos y montañosos siguen arriba.
3. Completar el ciclo de equipo (adquisición, tienda, forja, consumibles) una vez definidos recursos, recetas y economía; la base común ya existe.
4. Guerrero N3/N4 y migración de encuentros, junto con balance de experiencia.
5. Etapas aisladas y contenido faltante de la ruta regional; luego expansión montañosa previamente dejada para más adelante.
6. Compañeros, jefe regional y narrativa pendiente cuando estén disponibles sus escenarios y decisiones.

Ningún elemento reservado se convierte automáticamente en una tarea inmediata. Las decisiones abiertas se revisan con el creador; los sistemas existentes no se rehacen para añadir contenido.

Seguimiento ART-01/04, 30/11: verificadas las variantes con 189 comprobaciones y galería con 18; fuentes/mallas previas preservadas. Caleta y misiones conservan su ciclo. La medición del adorno al aparecer ya no depende del render; los diseños Anómalos canónicos de FAU-03 siguen pendientes. Ver VARIANTES_KLAIMYR_ANIMADAS.md.


Seguimiento visual 01/12: profeta integrado por la nueva imagen aprobada y bardo preparado para Praderas, sin ampliar mapa. Dos modelos/rigs originales para revisión, fuentes Blender y galería conservadas. No se migran cifras del profeta ni se inventan canciones. Detalles y límites en PROFETA_Y_BARDO.md.

## Revisión visual de Junco · muestra del 03/12/2026

- Implementada y pendiente de revisión del creador: muestra jugable independiente de Etapa 1, arquitectura original de junco/madera/paja y perfil 3D más definido. Ver JUNCO_ETAPA1_MUESTRA.md y Probar_Junco_Etapa1.cmd.
- Pendientes después de esa revisión: ajustar parecido/proporciones/paleta/densidad según devolución; extender plaza/taberna y muelle de Etapas 2/3; asignar edificios/oficios y trasladar NPC, siete encargos, defensas y barca conservando su progresión; comprobar transiciones entre etapas y luego evaluar Albor/perfil gráfico general. La aventura todavía conserva sus pueblos anteriores.
- No se declara arte final, nuevo servicio comercial o redistribución definitiva por construir esta muestra. Vegetación sin un pase nuevo de viento; agua local básica y viviendas secundarias cerradas. Sin nuevos paquetes externos.

## Junco · avance aprobado del 03/12/2026

La revisión de la muestra anterior ya fue aprobada. Implementadas las tres etapas con el estilo nuevo y el traslado de sus servicios/encargos, manteniendo progreso y transiciones. Vallas corregidas con exclusión de solares, galerías y escaleras. Ver JUNCO_TRES_ETAPAS.md.

Pendiente ahora: devolución jugando sobre disposición/densidad, servicios y viajes en una partida con encargos en curso. Después, si se prioriza, adaptar Albor y evaluar el perfil visual general. El nuevo edificio de herrería no implica recetas o economía nuevas; siguen pendientes de diseño. La vegetación y el agua conservan el alcance ambiental de prueba, sin arte final ni paquetes externos.

## Junco · cámara e interiores cerrados el 04/12/2026

Corregido el encuadre del acceso de prueba y habilitadas las tres casas ocupadas (taberna, herrería, casa del jefe) con conversación y circulación interior. Se conserva progreso y se verifica que los saludos no abran encargos antes de tiempo. Revisar jugando la cámara habitual y los interiores con Probar_Puerto_Junco.cmd; ver JUNCO_TRES_ETAPAS.md y las capturas actuales. Los saludos y el mobiliario son provisionales, sin nueva forja o economía. No se agregan habitantes o funciones a las viviendas decorativas restantes; Albor sigue siendo un frente posterior.

## Albor · continuidad visual del 04/12/2026

El creador eligió Albor y sus interiores como siguiente frente. Implementado el estilo costero aprobado sobre sus cinco viviendas y su taberna, sin redistribuir habitantes/misiones/servicios. Perfil definido local reversible, suelo arenoso sin cambiar colisiones, vegetación de borde, barcas y materiales originales. Taberna con entrada caminando y cámara interior a 35°. Cubiertas que despejan la cámara; sin nuevos assets ni canon. Revisar jugando Probar_Puerto_Albor.cmd, que usa progreso aparte. Detalle en ALBOR_ESTILO_COSTERO.md.

Pendiente después de esta entrega: devolución de escala/paleta/densidad en Albor; decidir si extender el acabado al sendero/Cayo/montaña. Interiores adicionales requieren habitantes o funciones definidos: las viviendas decorativas no reciben contenido inventado. El frente de Albor reemplaza las menciones históricas que lo dejaban para más adelante; no implica un cambio gráfico global ni nuevas misiones.

## Junco y Albor · acceso en aventura completa · 04/12/2026

Confirmados ambos pueblos actualizados en la aventura que abre el menú habitual, con siete encargos por pueblo y los requisitos originales. El lanzador es Jugar_Proyecto_Emblema.cmd en Emblema; Probar son ensayos aparte. Continuar conserva el progreso y adapta posiciones históricas de Junco. La revisión no incorpora misiones nuevas ni modifica cifras, recompensas o distribución. La prueba de integración y la matriz de desbloqueos cubren el flujo habitual; detalle en JUNCO_TRES_ETAPAS.md y ALBOR_ESTILO_COSTERO.md.

## Pueblos completos y costa · 04/12/2026

Implementada la regla nueva de un escenario por pueblo para Junco y Albor, con entrada/retorno, vista arquitectónica exterior y recorrido interior continuo. Pase de coherencia gráfica en exploración costera con la biblioteca original, conservando terreno, fauna, secretos y lógica. Plano/brújula y migración de guardados adaptados; sin paquetes externos. PUEBLOS_Y_COSTA.md reemplaza la división anterior de Junco.

Pendiente de devolución: distribución/densidad jugando, legibilidad de accesos y parecido entre vista exterior e interior. Riscabruna se revisará por separado, según la elección del creador; no se autoriza dividir o rehacer más ciudades por inferencia. No se agregan contenido de misión, recompensas o arte final por este pase.

## Corrección de riberas y Bastión · 04/12/2026

Resuelta la inconsistencia de pueblos insulares: tierra hasta el muelle, cauce y otra ribera, regreso visual a Bajíos y arcos retirados. Bastión conserva su dinámica y recibe un acabado original definido con embarcadero transitable. Dimensiones del fondo y detalles artísticos siguen revisables; no se agregan misiones o contenido canónico. Ver CONTINUIDAD_RIBERAS_Y_BASTION.md. Sustituye las referencias gráficas anteriores a accesos con marco/islas, sin borrar sus antecedentes.

## Arena/fachadas y embarque físico · 04/12/2026

Corregida la continuidad de color Bajíos–Junco; vista de regreso con decoración real y límite punteado sin rótulo enterrado. Fachadas completas desde fuera e interiores conservados. Los dos botes de Junco se abordan físicamente y exigen estar apoyado dentro para E hacia el Bastión, con el mismo requisito y advertencia. Paleta, densidad y colisiones de adaptación revisables. Detalle en ARENA_FACHADAS_Y_BARCAS.md. No abre contenido nuevo de la lista.

## Cierre del acceso exterior de Junco · 04/12/2026

Resuelto el rodeo de la línea de entrada con rocas bajas y bloqueo técnico contra saltos/nado, autorizado expresamente por el creador. Rocas separadas de los árboles; hueco único con fundido anterior y camino a Marismas libre antes del límite. Pueblo y progresión conservados. Composición visual ajustable, sin nuevo canon o assets externos. Ver CIERRE_ACCESO_JUNCO.md.

Seguimiento visual de pueblos, 05/12: revisión de 24 habitantes e incorporaciones de misión en REVISION_VISUAL_PUEBLOS.md. Instructores actualizados con albatros mostaza provisional autorizado; soportes/tablones y materiales de empalizadas coherentes con la costa. Continúan la arquitectura provisional de Riscabruna, el sicario del Cayo sin lámina específica y los diseños únicos por oficio/mobiliario final. No se declaran cerrados ART-01/02/05 por tener todos los NPC de los pueblos articulados. 107 comprobaciones sin fallos, importación y recorridos/encargo sin errores; sin depurador ni partida personal modificada.
Seguimiento del Bardo/instructor, 05/12: ENCUENTROS_PREVIOS_BARDO.md incorpora saludo en Junco, rincón musical provisional en el camino a Albor y conservación del encuentro de Praderas. Hombros del instructor corregidos en copia propia; habitantes originales intactos. Revisar jugando ubicación del bosque, saludo, música/tarareo y manos; letras/canciones ambientales definitivas siguen abiertas. 166 comprobaciones sin fallos, sin depurador ni partida personal modificada. El creador confirmó la ubicación entre Junco y Albor; la composición concreta sigue ajustable.
Bardo, devolución posterior 05/12: refinado facial aplicado a los dos modelos tras la observación de nariz plana; cuerpo/rig conservados. 189 comprobaciones sin fallos. Pendiente evaluar parecido jugando, junto con composición/música/textos ambientales; la ubicación entre Junco y Albor fue confirmada expresamente. No ampliar mapa o progresión por este cambio.
Alcance de cierre confirmado el 06/12: Salbruma hasta Serrabeak/Tableta con Guerrero y sus estilos. Propuesta operativa exhaustiva en PROMPT_ASTRA_CIERRE_ACTO_1.txt; no es constancia de implementación. Excluye prólogo, otras clases y construir Zona 2. Reconciliar filas históricas de división de pueblos/Bastión con sus correcciones posteriores. Consultar diferencias de doble salto/Estribos, etapas de Bajíos, Bardo testigo opcional y contenido aún abierto del remanente/Tableta/economía. El Bardo 3D actual sigue provisional, a la espera de que el creador eventualmente aporte otro modelo.

Seguimiento 06/12, modelos y Junco: corregida pérdida de pintura de Portavoz/Uscita/Escarión al exportar/importar. Contorno interior del pueblo bloquea salidas laterales y conserva acceso señalado/muelles. CORRECCION_PIGMENTOS_Y_CIERRE_INTERIOR.md documenta fuentes y pruebas. Pendiente revisión visual del creador jugando; no se da por aprobada una adaptación 3D final por recuperar sus colores.

07/12, Portavoz: agarres y superficies revisados por devolución del creador. Palma y orientación verificadas en cuatro armas, escamas ligadas a pesos de piel, dedos/garras curvados y rostro suavizado. AJUSTE_AGARRES_PORTAVOZ.md. El parecido artístico sigue pendiente de aprobación; conservar la referencia original.
