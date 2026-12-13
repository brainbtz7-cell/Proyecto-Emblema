# Asedio y ritmo de los combates

**Temporización vigente · 13/12/2026:** el aura sigue automática, pero ahora pulsa después de ambas acciones de la ronda, por Iniciativa del causante y solo mientras ambos siguen vivos. Usa las cargas conservadas al cierre. Vulnerable alcanza el cierre de la próxima ronda propia. Esto sustituye las menciones históricas a pulso tras cada principal propia; cifras intactas y balance anterior sin revalidar. Guía [CIERRE_DE_RONDA_Y_PASIVOS.md](CIERRE_DE_RONDA_Y_PASIVOS.md).

## Corrección vigente · 09/12/2026

Por devolución del creador, Aura de Asedio pasa a ser automática, como una postura permanente: activa desde que se crea el encuentro, sin acción de activación, preparación, botón o casilla activa. Se muestra debajo del turno/ubicación. Si el rival actúa primero, el aura ya está activa, pero no se regalan cargas ni pulsos: la primera carga llega al primer turno propio. Cada principal propia termina con un pulso según las cargas conservadas, salvo que ya haya victoria/derrota. No hay daño ni turno extra al entrar. Se conserva el sistema de gastos, regeneración y Vulnerable. El inventario explica su activación automática; guardados existentes de Asedio reciben la corrección sin reiniciar personaje.

Básico reducido de **1d6 + 4 + modificador de Resonancia** a **1d4 + modificador de Resonancia**, sin tocar atributos, precisión, curativos, Descarga o Detonación. Con Resonancia 13 el rango base pasa de 6–11 a 2–5 antes del ajuste compartido por nivel. El aura aporta por separado. Todos los valores siguen editables en KitAsedio. La eliminación del turno de activación compensa parte de la reducción sin mantener un básico desproporcionado.

La vara conserva escudo y agarres independientes, pero mide 1,94 m de extremo a extremo en su escala local, con asta estrecha y cristal pequeño. El proyectil sale de SalidaMagica en la punta real, sin origen flotando en la antigua posición de la cabeza de maza. No se rehace la anatomía del Portavoz.

Medición actual: **10.000 duelos**, N2/N3, cinco perfiles comunes y dos conductas (básicos con aura automática; uso de Descarga cuando hay cargas), 500 semillas por caso. Todos los casos cumplen en p90: máximo 4 turnos contra iguales y 3 contra inferiores. Mínimos por caso: 99,8 % en hasta cinco y 98,4 % en hasta tres; cero derrotas en esta muestra. Media máxima 2,73/2,14 respectivamente. Datos en herramientas/resultados/asedio_automatico_2026_12_09.json. No valida desgaste regional, N4, jefes o todas las políticas defensivas; no hay tope artificial de victoria. Las tablas de 08/12 siguientes son antecedentes de la calibración sustituida.

Sicario y Profeta migrados al motor/arena actuales mediante perfiles editables sicario_prueba.tres y profeta_prueba.tres. Conservan 16/22 PV, misión, ubicación, retiradas y retorno automático. El Profeta mantiene 15 turnos propios, marca de jefe sin ajuste para comunes y premio incluido en su hito. El Sicario conserva recompensa por derrota única. Nivel 1 mantiene el nivel de premio anterior; atributos, protección, dados/patrones y ataque mágico del Profeta son equivalencias provisionales, no nuevas reglas canónicas. FichaRival permite elegir atributo ofensivo/tipo de daño, conservando Fuerza/físico por defecto en las fichas anteriores. Sin inmunidades añadidas a los jefes.

Los interactuables de esos encuentros tienen prioridad 1 frente a fauna cercana, para que un Krabchio no impida seleccionar al Sicario. El resto conserva prioridad 0 y desempate por distancia. No se reubican las siete criaturas ni se desactiva su caza. Riscabruna continúa con arquitectura/terreno provisionales y se deja intacta por decisión expresa: esperar su mapa antes de reconstruirla.


### Verificación del 09/12

Sin ventanas o depurador: Asedio 37 e integración 22; perfiles de Albor con las seis subclases y vara 32; menú/archivo 90; agarres/Portavoz 137; Profeta/Bardo 23; Muro 64; Asesino 50; Duelista 34; motor v2 36; Uscita 57 y ritmo 32, sin fallos. Cadena completa de investigación por interacciones reales: Sicario, nota, acusación, jefe acompañante, testimonios, retirada del Profeta, victoria, desaparición y siguiente misión, sin duplicar cierres. Movimiento/agua/reaparición y encargo histórico correctos. Lanzadores habitual y Asedio importan e inician menú con cero ERROR/WARNING. Se usan perfiles y archivos temporales; la partida personal no se carga ni sobrescribe. QA-03 conocido persiste al cerrar movimiento, encargo e investigación (cuatro instancias ObjectDB). No se declara corregido ese aviso ni aprobada visualmente la vara a partir de pruebas headless.

## Antecedente · Estado del 08/12/2026

Asedio se incorpora a la aventura principal: Nueva partida → Clérigo → Asedio. Es la cuarta combinación jugable, junto con Especialista, Bárbaro y Muro. Conserva movimiento, cámara, mapa, modelo del Portavoz, equipo, encargos, EXP y guardado compartidos. El prototipo comienza en nivel 2, igual que las otras opciones.

También existe `Probar_Clerigo_Asedio.cmd`, en esta carpeta y en Emblema. Usa un perfil separado en `Codex/PerfilesPrueba/ClerigoAsedio`; no reemplaza la partida habitual. El acceso de prueba reutiliza la preparación y comprobación del lanzador de Muro. Los dos ofrecen `/comprobar` sin ventana.

## Fuentes y decisiones

Reglas documentales: Progresión y Clases v16, sección 12.2, y Maestro v66. Clérigo tiene 20 PV iniciales y +10 por nivel. Asedio equipa cetro/escudo y ataca con Resonancia. Las cargas impares dan Ataque y las pares Defensa; los bonos se recalculan después de gastar. Activas N2, pasivas N3 y las cuatro alternativas N4 siguen sus efectos, costes y enfriamientos documentados cuando están fijados.

Decisiones provisionales aceptadas por el creador durante este bloque:

- Insignia «Aura de Asedio», una acción principal para activarla durante la pelea. No sustituye al ataque ni actúa como preparación gratuita.
- Una carga al inicio de cada turno propio, incluido el primero, máximo igual al nivel. Cada pelea comienza desde cero antes de su primer turno; no se guardan cargas, aura ni barreras.
- Aura automática al final de cada acción principal propia, usando las cargas que queden. Sin cargas no hay pulso ni daño de la pasiva del aura. No pulsa sobre un rival ya derrotado.
- Detonación de cuatro cargas deja Vulnerable hasta terminar el siguiente turno propio. Así alcanza el pulso posterior, cuando ya se regeneró una carga; el creador aceptó expresamente esta corrección de temporización.

Las cifras ofensivas y de curación siguen siendo de ensayo, no canon final. Se concentran en `nucleo/combate/kit_asedio_prueba.tres` / `kit_asedio.gd`. Cetro 1d6, daño fijo +4 y precisión +4; atributos F8, A9, Arc7, Res13, Elo8. El total de atributos coincide con el usado por Muro, intercambiando Fuerza y Resonancia. Salud y crecimiento se comparten mediante `KitDeClerigo`.

## Habilidades implementadas

Elegir desde I → Habilidades, pasando el mouse para leer y confirmando. Se conserva una elección por hito; no hay respec gratuito ni cambio de clase durante la partida.

| Hito | Opciones |
| --- | --- |
| Insignia | Aura de Asedio: 2 de daño base por carga al final del turno propio |
| N2, una activa | Descarga de Asedio: 2 cargas, 10 de daño mágico base, CD2; Guardia de Carga: 1 carga, Ventaja defensiva y devolución al fallar el rival, CD2; Transfusión Arcana: 1 carga, 20 % de Salud máxima, CD3; Sello Debilitante: 1 carga, Desventaja al próximo ataque rival, CD2 |
| N3, una pasiva | Aura intensificada: +1 al daño total de cada pulso con cargas; Vampirismo resonante: recupera 25 % del daño mágico efectivo |
| N4, una activa | Detonación: 2–4 cargas, 6 de daño mágico base por carga y Vulnerable con 4, CD3; Bastión Resonante: 2–3 cargas, 4 PV de barrera por carga y Ventaja con 3, CD3; Transfusión Profunda: 2–4 cargas, 12 % de Salud por carga y limpia un estado con 4, CD4; Sello de Ruina: 2–3 cargas, Defensa rival -1 durante 2/3 turnos y Desventaja a su próximo ataque, CD4 |
| N4, atributo | +1 a un atributo, por el mismo selector del Clérigo |

Las técnicas de nivel 4 abren una elección explícita de cargas. Muestran efecto, coste y acierto para ese gasto; cancelar no consume recursos, acción o CD. El porcentaje descuenta primero los bonos que se perderán al gastar cargas. No se ofrece un coste inaccesible aunque otro coste de esa técnica sí sea posible.

La barrera absorbe antes de descontar PV y devuelve una carga si detiene por completo un impacto. La curación se limita a la Salud máxima; Transfusión Profunda de cuatro puede usarse con Salud completa para limpiar un estado. Limpia uno de los estados implementados, priorizando Sangrado, Herida, Desventaja y reducción de Defensa. Ruina renueva su duración sin acumular la reducción consigo misma.

El robo de vida usa el daño que realmente perdió el rival después de barreras y del límite de sus PV; no el daño excedente de un remate. Conserva fracciones hasta completar un PV y descarta excedentes al llegar a Salud completa. Funciona con cetro, hechizos y aura.

## Ritmo para todas las clases

El creador precisó que el criterio es transversal: enemigos del mismo nivel, hasta cinco turnos como objetivo práctico; enemigos inferiores, uno a tres. Los jefes conservan sus mecánicas. Esto reemplaza el criterio previo de cinco para cualquier enemigo ordinario.

Las primeras 40.000 simulaciones mostraron que Guerrero todavía podía promediar casi cinco turnos contra inferiores. Se añadió `RitmoDeCombate`, compartido por las cuatro variantes, con parámetros provisionales en `nucleo/combate/ritmo_prueba.tres`:

| Relación con el rival ordinario | Piso de acierto base | Daño saliente |
| --- | --- | --- |
| Mismo nivel | 80 % | ×1,25 |
| Nivel inferior | 90 % | ×2, una sola vez, sin acumular por cada nivel |
| Nivel superior o jefe | Conserva las reglas de su ficha | ×1 |

El piso propio de Uscita (80 %) sigue funcionando independientemente. En el Guerrero inicial N2 frente a Uscita N1, el ajuste de nivel da 91,25 % real. Ventaja, Desventaja y la canción del Bardo siguen operando. El bono y el multiplicador son visibles en la ficha y las ayudas de combate. Los valores base de clase no se sustituyen por resultados ficticios en la interfaz.

El ajuste de daño se aplica una sola vez, después de los refuerzos de cada clase y antes de barreras/daño efectivo/robo de vida. Incluye aura y respuestas de escudo; no altera la cantidad de acciones, las preparaciones de tres turnos de Muro, los costes o el daño rival. Sangrado conserva su valor propio anterior. El Capitán tiene `es_jefe = true`; los jefes futuros deben declarar ese campo. Sicario y Profeta fueron migrados el 09/12; ver corrección vigente.

No se instala un tope que otorgue victoria o derrota por llegar al turno objetivo. Las tiradas y las elecciones defensivas pueden extender casos individuales. Cada clase futura deberá volver a medirse con este criterio; el recurso compartido no sustituye la definición de sus armas y habilidades.

## Medición reproducible

`herramientas/medir_ritmo_clases.gd` usa el motor real y semillas reproducibles. Muestra final de 80.000 duelos: 1.000 por combinación de variante, nivel 2/3, cinco especies existentes y dos conductas (básicos y uso del núcleo). Todos comienzan con Salud completa y protección inicial. Se probaron Uscita, asaltante, Escarión, Krabchio y Desgarracarnes; no jefes ni el desgaste de una cadena completa de misiones.

Un turno medido es una oportunidad de acción propia; la respuesta del rival no se cuenta como otro turno del jugador. La simulación no incluye las elecciones de nivel 4.

| Variante | Menor proporción en ≤5, mismo nivel | Menor proporción en ≤3, inferior |
| --- | --- | --- |
| Especialista | 96,5 % | 93,5 % |
| Bárbaro | 96,3 % | 95,8 % |
| Muro | 95,1 % | 94,2 % |
| Asedio | 99,5 % | 99,1 % |

En todas las combinaciones, el percentil 90 cumple el objetivo. La conducta de preparar Represalia comienza necesariamente con tres turnos de preparación y algunas descargas fallidas pasan al cuarto. No se afirma que todas las peleas duren tres o cinco como máximo.

Datos anteriores y posteriores en `herramientas/resultados/ritmo_clases_antes_2026_12_07.json` y `ritmo_clases_2026_12_07.json`. Las pruebas aritméticas con dados conocidos desactivan solo el ajuste de ritmo de su ficha de referencia; las pruebas específicas y los encuentros reales lo mantienen activo.

## Presentación, compatibilidad y límites

Cetro y escudo son geometría original provisional, con agarres independientes. Lanzamiento desde la punta del cetro, proyectil, pulso de aura, curación y protección originales; no se agregan assets externos. La malla, el rostro y la animación de locomoción del Portavoz no se reconstruyen. El HUD conserva su formato y muestra aura/cargas/bonos y barrera. Inventario, elección de atributos y guardado reutilizan la infraestructura de Muro.

El archivo histórico `equipo_guerrero` se conserva como contenedor de clase y subclase. Cargar Asedio reconstruye su propio kit antes de restaurar PV y elecciones; Muro y Guerrero siguen siendo compatibles. No se conservan estados de combate entre encuentros o al descansar/cargar.

Pendientes: estilos aprendidos e instructor específico de Clérigo, respec pago, desarrollo posterior al nivel 4, fórmulas finales de las magias de daño fijo, catálogo completo de resistencias/estados mágicos de enemigos, evaluación artística final y calibración de sus nuevas fichas. Las funciones abiertas se mantienen identificadas; no se declara completo el Acto 1 ni todas las clases.

## Verificación · 08/12/2026

Sin ventanas ni depurador: Asedio 36 comprobaciones de reglas y 21 del recorrido de menú, elección, archivo aislado, arena, costes, aura, Vulnerable, victoria y EXP; ritmo compartido 22; menú de cuatro variantes 62; acierto de Uscita 41. Regresiones de Muro 64, reglas v2 36, kit Guerrero 36, pasivas Guerrero 40, interfaz de pasivas 25 y Portavoz/armas 85: todas sin fallos. El ensayo de elección de cargas espera los cuadros de cierre de la ventana antes de simular la siguiente apertura.

Movimiento, caída/reaparición en agua y entrega del encargo histórico completados. Importación y menú del acceso habitual y del lanzador de Asedio sin errores. Los perfiles de ensayo están separados; no se cargó ni sobrescribió la partida personal. Persiste el aviso histórico QA-03 de cuatro instancias ObjectDB al salir de las pruebas de movimiento/encargo e interfaz de pasivas; no se presenta como una regresión resuelta. La presentación nueva queda pendiente de revisión visual jugando por el creador.
