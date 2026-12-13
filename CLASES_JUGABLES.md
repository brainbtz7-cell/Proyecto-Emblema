# Clases jugables

**Cazador integrado · 13/12:** cuatro clases y **ocho variantes**. Nueva partida → Explorador → Cazador usa arco y la misma aventura; Acecho/En la mira, Pulso y tres flechas obtenidas mediante especiales. Catálogo de cacerías/guardado/HUD comunes, cifras editables y sin cambio de clase de partidas existentes. Guía [CAZADOR_Y_CACERIAS.md](CAZADOR_Y_CACERIAS.md). 280 controles ligeros aprobados; prueba completa y balance pendientes de permiso. Las menciones históricas a Cazador por definir y siete variantes quedan sustituidas.

**Vigente 13/12:** cuatro clases y siete variantes en el menú. Duelista ya ofrece abanicos N2–4 aprobados, pasivas y Contrarréplica/Parry en I → Habilidades; sustituye las menciones históricas a elecciones inexistentes. Guerrero agrega Buey global y técnicas N4. Domador tiene cuatro especiales y tres órdenes, con revisión física pendiente. Guías DUELISTA_JUGABLE.md/GUERRERO_NIVEL_4.md/DOMADOR_Y_CACERIAS.md. No se implementaron Cazador ni Mago sin acordar sus reglas.

**Actualización 09/12:** aura de Asedio automática, básico reducido y vara larga. Sicario/Profeta usan el motor/arena actuales para las seis elecciones de clase/subclase. Se conservan sus misiones y guardados; detalles en ASEDIO_Y_RITMO.md. Las menciones a encuentros históricos de los bloques anteriores son antecedentes sustituidos.

## Pícaro Asesino · Integración N1–4 · 08/12/2026

Frente vigente: ASESINO_JUGABLE.md. Seis opciones en el menú normal: Guerrero Especialista/Bárbaro, Clérigo Muro/Asedio y Pícaro Duelista/Asesino. Asesino dispone de dos dagas, Camuflaje gratuito antes de la principal, técnicas/pasiva/atributo por hito y guardado compartido. El prototipo inicia en N2: elegir técnica en I → Habilidades. Probar_Picaro_Asesino.cmd conserva un perfil separado. No se cambia de clase durante la aventura.

Propuesta 0.2 aceptada para implementación; magnitudes editables y 44.000 duelos de ensayo descritos en la guía. Camuflaje no exige un turno extra ni dispara un básico automáticamente. Los abanicos del Duelista, N5+ y encuentros históricos siguen pendientes; los bloques siguientes conservan antecedentes de cada entrega.

## Pícaro Duelista · Núcleo integrado · 08/12/2026

Frente vigente: DUELISTA_JUGABLE.md. Nueva partida ofrece además Pícaro → Duelista · Núcleo en prueba: espada corta/daga, Parry, Lecturas y dos Guardias. Salud 16/+8 y uso de Agilidad documentales; +4 Defensa, principal cada turno, cerrada al 75 % y apertura inicial aprobados provisionalmente. Elección fija de clase, guardado y servicios compartidos; prueba separada Probar_Picaro_Duelista.cmd.

Los abanicos N2/N3/N4 y mejoras de insignia siguen sin diseño; no se completan por inferencia. Inventario informa los pendientes y ofrece el atributo común N4. Medición de 30.000 duelos y criterios transversales en la guía. Las cifras de los bloques siguientes son antecedentes de sus respectivos pases.

## Asedio incorporado y criterio por nivel · 08/12/2026

Frente vigente: ASEDIO_Y_RITMO.md. El menú ofrece Guerrero Especialista/Bárbaro y Clérigo Muro/Asedio. Ambos Clérigos comparten vida, selección y guardado; Asedio tiene cetro, aura, cargas, barreras y sus elecciones N2–4. Probar con el acceso habitual o Probar_Clerigo_Asedio.cmd, de perfil separado.

Por precisión posterior del creador, el ritmo se mide por nivel: comunes iguales hasta cinco turnos, inferiores de uno a tres, en todas las clases. Configuración compartida y 80.000 simulaciones descritas en esa guía. Los jefes quedan fuera. El piso propio de Uscita sigue en 80 %, pero la ventaja de nivel eleva al Guerrero inicial frente al Uscita N1 a 91,25 %. Las cifras/tablas de los bloques siguientes son antecedentes anteriores a este ajuste.

## Nueva partida y acierto de Uscita · 07/12/2026

Actualización posterior al bloque de Muro: el acceso habitual `Jugar_Proyecto_Emblema.cmd` abre el menú principal. Elegir **Nueva partida → Clase → Subclase → Empezar aventura**. Opciones integradas: Guerrero Especialista, Guerrero Bárbaro y Clérigo Muro. Cada opción prepara su arma e insignia en la misma aventura de Salbruma. Asedio y las clases todavía pendientes no se ofrecen como jugables.

Especialista comienza con lanza, Bárbaro con mandoble y Muro con maza/escudo. La clase se conserva fija; se mantiene el aprendizaje posterior de estilos dentro del Guerrero. Al elegir Bárbaro no se regala el aprendizaje de Especialista. Seleccionar o cancelar no modifica el archivo existente; la confirmación de reemplazo aparece después de elegir. Continuar conserva la clase y los estilos guardados.

Por pedido del creador, Uscita incorpora `acierto_base_minimo_jugador = 0.8`, editable en `nucleo/combate/combate_jugable_config.json`. El motor calcula el menor bono entero necesario al comenzar cada encuentro, sin condiciones sobre la clase o el atributo usado para atacar. La ficha inicial del Guerrero pasa de 72,25 % a 81,25 %: +3 Ataque contra esa fauna. Personajes con acierto superior conservan su precisión sin rebaja ni bono innecesario. `FichaRival` expone el mismo parámetro para futuros perfiles; los rivales actuales distintos de Uscita lo tienen en cero.

El ajuste entra en la tirada real, la ficha y los porcentajes al pasar el mouse, también al continuar una partida existente. La prueba exhaustiva confirma 325 impactos entre las 400 parejas posibles de D20 del Guerrero inicial. Se conservan el fallo de 1, el crítico de 20, las mejoras por Ventaja, la canción de Ataque del Bardo y las penalizaciones de estados. Es un piso de acierto **base**, antes de estados, acompañantes o Guardia; no es una eliminación de rachas de fallos ni una alteración del daño.

Comprobaciones específicas: `herramientas/prueba_acierto_uscita.gd` (33) y `herramientas/prueba_inicio_clases.gd` (48). Se recorren las tres selecciones hasta la aventura real, sus armas/insignias/PV e inventario, guardado separado y cancelación sin modificar el archivo. Los ensayos aritméticos históricos fijan un perfil neutro para conservar sus empates/dados conocidos; las pruebas nuevas y los combates reales conservan la ayuda de caza. Regresiones: Muro 64, reglas v2 36, kit 36, pasivas 40 e interfaz de pasivas 25 sin fallos; movimiento/agua y encargo histórico completos. Importación y menú comprobados con el acceso habitual, sin ventana ni depurador.

## Incorporación de Clérigo · 07/12/2026

El creador pidió empezar las demás clases y confirmó Clérigo, primero Muro y después Asedio. Esta decisión amplía el alcance anterior del cierre de Salbruma, que incluía solo Guerrero. No da por terminado el Acto 1 ni las demás clases.

Fuentes de reglas: Progresión y Clases v16, sección 12, y Maestro v66, sección 9.10. Se conservan los originales. Cifras de ensayo concentradas en `nucleo/combate/kit_muro_prueba.tres` y su script `kit_muro.gd`.

## Cómo probar Muro

Abrir `Probar_Clerigo_Muro.cmd`, también disponible en la carpeta Emblema. El menú preselecciona Clérigo — Muro para Nueva partida. Usa un perfil propio en `Codex/PerfilesPrueba/ClerigoMuro`, separado de la partida habitual. Continuar recupera la partida de ese perfil.

El lanzador habitual ofrece ahora una pantalla de clase y subclase después de Nueva partida. Confirmar el reemplazo de una partida existente sustituye el progreso de ese perfil; Continuar no cambia su clase. No hay cambio de clase durante la aventura.

El prototipo mantiene su inicio de nivel 2. Muro tiene Represalia desde nivel 1 y 20 PV iniciales, +10 por nivel. En nivel 2 tiene 30 PV. Elegir una técnica desde I → Habilidades, pasando el mouse para leer su descripción y confirmando. En nivel 3 elegir una pasiva; en nivel 4 elegir una técnica adicional y +1 a un atributo. Las elecciones no se sustituyen gratuitamente. Respec pago sigue pendiente de economía.

## Implementación

- Represalia se activa antes del enemigo, incluso si Muro tiene menos Iniciativa. Activar consume la acción principal y cuenta como primer turno. El segundo y tercer turno conservan una acción para Guardia o escudo. Descarga después de la acción rival del tercero; no se descarga si el personaje murió.
- Las acciones ordinarias respetan la Iniciativa. Con Muro lento se eligen antes para presentar una sola ventana de decisión, pero se ejecutan después de la respuesta rival. La Guardia previa conserva su duración hasta entonces.
- La ficha mejora automáticamente el porcentaje almacenado y N por bloqueo en niveles 1–4. El CD de la insignia comienza después de descargar. El básico tiene CD de un turno y está bloqueado durante la preparación.
- Técnicas N2: Guardia de Baluarte, Rebote de Escudo, Quebrantaguardia y Golpe de Campana. Una sola elección.
- Pasivas N3: Peso de la Maza y Guardia Paciente. Una sola elección.
- Técnicas N4: Escudo de Resonancia, Contragolpe de Baluarte, Aplastamiento y Derribo de Maza. Una sola elección; Derribo una vez por pelea y solo niega acción si interrumpe una preparación.
- Maza y escudo originales provisionales sobre el rig actual del Portavoz, en exploración, inventario y arena. Golpes descendentes; el escudo permanece en la mano izquierda. No se modifica la malla aprobada del personaje.
- Vida, equipo, curativos, encargos, EXP y regreso tras victoria usan los sistemas compartidos. El instructor del Guerrero reconoce la clase y no la convierte.
- Guardado conserva el nombre histórico `equipo_guerrero` para no invalidar archivos anteriores; su campo `clase` selecciona el perfil correcto. Si falta, se restaura Guerrero. Se restaura la clase antes de limitar PV para no recortar la Salud mayor del Clérigo.

## Valores pendientes y criterios de ensayo

El creador aceptó provisionalmente que el primer básico que acierte niegue una acción rival, una sola vez por pelea, y que el siguiente intento básico después de Represalia obtenga +25 % de daño. Ambos son editables.

Objetivo confirmado: enemigos comunes en torno a un máximo práctico de cinco turnos. Los jefes conservan sus mecánicas, incluida la alternativa pacífica de Serrabeak en el turno 12. La simulación usa el motor real y dados aleatorios reproducibles. No introduce un corte automático ni una victoria por alcanzar cinco turnos; los fallos y las decisiones defensivas pueden extender una pelea.

Convenciones de prueba por falta de fórmula cerrada: B de referencia es el daño medio de un básico, con modificador de Fuerza y daño del arma. Las fracciones de acumulación se suman y se redondean al descargar. Un fallo numérico enemigo, salvo su 1 natural automático, cuenta como golpe detenido por escudo. Las respuestas de escudo hacen su propia tirada y no conceden otro turno. Rebote/Contragolpe se conservan hasta el siguiente turno propio. Todo esto queda sujeto a revisión jugando.

### Calibración aplicada

El ensayo inicial de maza 1d6, daño fijo +1 y precisión +2 producía medias de hasta 9,88 turnos al preparar Represalia. Se reemplazó por maza 1d8, daño fijo +6 y precisión +8, con los atributos actuales. El escudo suma +1 Defensa. Son valores de ensayo, no estadísticas finales de esas armas para otras clases.

Para sostener el objetivo de una descarga de aproximadamente 1,5–2 básicos, la fórmula de prueba es `redondear(1,5 × B + daño almacenado + N por bloqueo)`, con una tirada de Ataque que obtiene +4 por la preparación. La parte base 1,5 B y la precisión adicional son decisiones de calibración provisionales; la ficha no cerraba una fórmula completa de descarga. Se pueden editar ambas sin tocar el motor.

Simulación final: 40.000 duelos, 1.000 semillas por combinación, niveles 2 y 3, protección inicial y cinco rivales comunes. Se probaron cuatro conductas: ofensiva, Represalia con Quebrantaguardia, Represalia con Guardia de Baluarte y Represalia con Rebote. No se incluye el tiempo real de animación ni un jugador que se limite a defender indefinidamente.

| Conducta | Mayor media entre rivales/niveles | Menor proporción terminada en hasta 5 turnos |
| --- | --- | --- |
| Ofensiva | 2,61 | 98,0 % |
| Represalia + Quebrantaguardia | 3,30 | 96,8 % |
| Represalia + Baluarte | 3,43 | 92,0 % |
| Represalia + Rebote | 3,37 | 93,2 % |

Los cinco rivales son Uscita, Asaltante Klaimyr, Escarión, Krabchio y Desgarracarnes. Todas las combinaciones tienen percentil 90 de duración de cinco turnos o menos; hubo cero derrotas en esta muestra de enemigos comunes. Se espera dificultad de los jefes y del desgaste entre encuentros, cuyo balance completo no se da por verificado. Una racha de fallos puede superar cinco turnos. No se afirma un límite absoluto incompatible con las tiradas o con elegir Guardia continuamente.

Datos conservados en `herramientas/resultados/balance_muro_2026_12_07.json`. La herramienta usa el motor real con una semilla reproducible por duelo y conserva los perfiles rivales existentes. La vida o reglas de los enemigos y el Guerrero no se alteran para lograr esta cifra.

## Límites y próximos bloques

La primera entrega fue Muro. Asedio ya se incorporó en el bloque posterior, documentado en ASEDIO_Y_RITMO.md; allí se distinguen sus números de ensayo y los pendientes del Clérigo completo.

Sicario y Profeta siguen usando el combate histórico, igual que antes. No se consideran adaptados a Muro: migrarlos al motor compartido es necesario antes de declarar el recorrido completo del Clérigo por Albor. No se inventan sus fichas en este bloque.

La magia enemiga y sus estados aún no tienen un catálogo final. Escudo de Resonancia se comprueba con un ataque mágico de ensayo, sin afirmar que ya existan todos esos enemigos. N5+, respec, adquisición de equipo propio adicional y presentación artística final siguen pendientes. Pícaro necesita sus abanicos; Cazador y Mago su desarrollo de núcleo; Domador sus habilidades/misiones posteriores.

## Verificación

Pruebas sin ventana ni depurador. `herramientas/prueba_clerigo_muro.gd` comprueba el motor, selección desde el menú, inventario real, guardado aislado, restauración histórica, combate real y retorno con EXP. `herramientas/medir_balance_muro.gd` compara números mediante duelos reproducibles. No se toca la partida personal ni se agregan paquetes o assets externos.
