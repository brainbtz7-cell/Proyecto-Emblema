# Revisión de jugabilidad de Puerto Junco

24/11/2026. Pedido del creador: corregir marcha, distribución y continuidad de encargos, presencia de enemigos, admisión a Albor, arsenal aprendido, ayudas de habilidades y comenzar los habitantes aprobados.

## Cómo probar

Cerrar una instancia anterior y abrir `Jugar_Proyecto_Emblema.cmd` desde la carpeta Emblema del escritorio. Continuar conserva el progreso.

1. **I → Armas:** muestra las cuatro armas de práctica, la equipada y por qué otra está bloqueada. No añade compras, botín ni un cambio de clase.
2. **E junto al instructor de Junco:** elegir estilo, Entrenar, técnica y Confirmar. Las opciones muestran sus descripciones al pasar el mouse. Requiere nivel 2 para confirmar una técnica. Cancelar no aprende el nuevo estilo.
3. Después se alterna entre armas de estilos aprendidos desde **I → Armas**, sin volver al instructor para activarlos. Cada estilo recupera su técnica y su pasiva. La clase sigue siendo Guerrero.
4. **Tab → Diario:** muestra las entregas de Junco y las ofertas habilitadas, además de misiones aceptadas e historial. Hay siete encargos por tandas, no siete ofertas iniciales.
5. **Guardia junto al muelle:** ofrece Mermar sus filas. Seguir la ribera al norte hasta Caleta de las Redes Rotas. La brújula mantiene una marca de Caleta durante el encargo; los puntos rojos son enemigos cercanos. El pescador de Uscita ocupa la posición anterior del guardia en la entrada del pueblo.
6. Entregar los siete encargos de Junco abre el acceso físico a Puerto Albor. Lograr un objetivo sin entregarlo todavía no abre la ciudad.
7. En combate, pasar el mouse sobre Atacar o una técnica ofensiva muestra su probabilidad de acierto actual. La cadena indica el primer impacto; curación, Guardia y postura no inventan un acierto ofensivo.

Los ocho asaltantes ya se generaban en Caleta. Se comprobó su presencia y visibilidad y se aclaró su localización; no se movieron al pueblo ni se alteraron bajas persistentes. Los puntos derrotados siguen vacíos hasta descansar en una posada.

Corrección posterior del 28/11/2026: faltaba la interacción manual del prefab. Un protagonista de nivel 2 ya no desencadenaba la agresión automática del rival de nivel 1 y tampoco podía enfrentarlo con E. Se añadió **E → Enfrentar Klaimyr**, conservando esa regla de agresión, distribución, bajas y reposición al descansar. Emboscada/Última Marea reutilizan la zona para no duplicarla. Los modelos enemigos siguen siendo provisionales. Ver **AUDIO_Y_KLAIMYR.md**.

## Cambios y configuración

| Frente | Implementación |
| --- | --- |
| Marcha | `jugador/figura_portavoz.gd`: IK compartida de dos segmentos, apoyo/recuperación y planta estable. Exportados largo de paso, altura, ritmo y límite de ajuste al suelo. Sin cambios de movimiento físico ni rig Blender. |
| Inventario | `interfaz/inventario_de_exploracion.gd`: pestaña Armas, selección, estado, bloqueo y equipamiento por la API del jugador. |
| Estilos y guardado | `nucleo/estilo_del_guerrero.gd`, `jugador/jugador.gd`: aprendizajes y técnicas confirmadas por estilo; activación por arma y autoguardado. Clase fija. |
| Instructor | `personajes/instructor_de_estilos.gd`, `interfaz/dialogo.gd`: descripción opcional por botón, selección y confirmación antes de enseñar/equipar. |
| Ayudas | `interfaz/boton_con_ayuda.gd`, `panel_pasivas_guerrero.gd`: descripciones con ancho limitado; las pasivas mantienen su elección aparte. |
| Acierto v2 | `nucleo/combate/motor_de_combate.gd`, `interfaz/combate_de_prueba.gd`: resolución y consulta comparten modificadores; distribución exacta de d20 sin consumir estados ni RNG. |
| Acierto anterior | `interfaz/combate_de_prueba_legacy.gd`: porcentaje por su regla de umbral/certero; continúa pendiente la migración de humanos a v2. |
| Cadena y orientación | `nucleo/encargos.gd`, `interfaz/menu_de_pausa.gd`, `personajes/dador_de_encargos.gd`: consulta común de entregas/ofertas y aviso de siguiente tanda. |
| Caleta | Indicación en `encargos/puerto_junco_guardia_asaltantes.tres`, marca en `interfaz/brujula_de_exploracion.gd`, pasto alto reducido en `mundo/salbruma/pasto_de_salbruma.gd`. |
| Acceso a Albor | `mundo/acceso_de_ciudad.gd`, instancia `AccesoAlbor` en Salbruma. Cadena, recinto, entrada exterior y altura técnica exportados. Barricada visible provisional; colisión de huella completa y recuperación exterior de cargas dentro del recinto. Incluye borde inundado. |
| Escena | `mundo/salbruma/salbruma.tscn`: intercambio de Guardia/Pescador, tres visuales y acceso. Conserva nodos, IDs, encargos, trazado y dimensiones del mundo. `interfaz/mapa_de_salbruma.gd` alinea las indicaciones con las posiciones y el acceso. |
| Habitantes | `personajes/dador_de_encargos.gd` acepta PackedScene visual opcional, conservando colisión/encargos/orientación. `mundo/punto_de_descanso.gd` añade la tabernera junto al banco, con colisión propia y el mismo servicio de descanso. |

La admisión de ciudad es una solución provisional de gameplay solicitada por el creador, no un cierre narrativo nuevo. No divide el mapa en etapas ni sustituye las futuras transiciones. El marcador exterior explica las entregas pendientes. Las partidas históricas conservan misiones/avance; si cargan dentro de Albor sin las siete entregas, el personaje se coloca fuera para completar Junco.

## Tres habitantes por los diseños aprobados

Fuentes del archivo del creador `Emblema_Imagenes_Desde_2026-10-05_Completo.zip`, carpeta `04_Personajes_y_Habitantes`:

- **Pescador albatros de estilo toon:** elegido expresamente entre las dos variantes. Sombrero de paja, caña con hilo/boya/carrete, chaleco azul, faja, red y pantalón recogido.
- **Jefe pescador albatros de Puerto Junco:** cuerpo más robusto, abrigo azul largo abierto, alamares, cuerda cruzada, broche de concha, bolsa y red.
- **Tabernera albatros de fantasía:** corpiño petróleo, falda terracota con pliegues, delantal con bolsillo/bordado y llavero.

Mallas originales en Blender, materiales básicos y exportaciones GLB; no son arte final ni una aprobación automática de los modelos 3D. Requieren revisión de parecido, proporciones, rostro y acabado. Comparten anatomía de albatros, pero tienen siluetas y prendas propias. No se incorporaron guardias ni el resto del pueblo sin su adaptación particular.

Fuentes editables e imágenes: `arte_fuente/habitantes_junco/`. `procedencia.json` identifica archivo original y SHA-256 de cada referencia. Exportaciones de juego: `personajes/modelos/habitantes/`. Generador reproducible: `herramientas/blender/construir_habitantes_junco.py`. Presentación renderizada: `herramientas/captura_habitantes_junco.gd`. No se descargaron recursos externos ni se publicaron archivos/remotos.

## Compatibilidad

Los campos `aprendidos` y `confirmados` son opcionales. Una partida anterior conserva estilo, arma, técnicas y pasivas almacenadas; se reconoce el estilo activo y el Especialista inicial. Antes no había evidencia de si una técnica era una elección o el valor automático, ni historial fiable de todos los estilos visitados. Por eso, antes de cambiar de arma debe confirmarse la técnica con el instructor; no se conceden aprendizajes históricos inventados. Una vez confirmado se conserva y alterna desde el inventario.

Una partida anterior con técnica almacenada conserva también su segunda casilla activa, sin que esa migración habilite cambios de arma. La marca `tecnica_heredada` conserva ese estado al volver a guardar y desaparece al confirmar la elección. Una partida nueva sin técnica confirmada mantiene la insignia; la segunda casilla se habilita al elegir. Los valores de armas y préstamo gratuito siguen siendo los anteriores de prueba, sin inventar propiedades de botín/compra/crafteo. Cambiar de arma durante combate continúa bloqueado.

## Verificación

- `prueba_revision_jugabilidad.gd`: **77 comprobaciones**, sin fallos. Escena real, posiciones, ocho enemigos, bloqueo físico por camino y agua, recuperación de carga, instructor/cancelación, descripciones, inventario, restauración, acierto, victoria/retorno, siete entregas, acceso y apoyo de pies. Capturas GPU en `../RevisionJugabilidad/Capturas`.
- `prueba_probabilidad_acierto.gd`: **11 comprobaciones**, sin fallos. Compara porcentajes contra los 400 resultados reales normales y los 8000 de Rompeguardia con Ventaja; prueba ventajas, cancelación y consulta sin mutaciones/RNG.
- Regresiones: kit **36**, pasivas **40**, interfaz N3 **25**, desbloqueos **369**, Portavoz/armas **50**, ciclo de combate/descanso **39**, vida/equipo/natación **43**; sin fallos. Instructores y las ocho técnicas por botones también correctos.
- Movimiento/cámara/agua y encargo de Uscita verificados con `captura.gd prueba` y `captura.gd encargo` en GPU. Importación sin ERROR/WARNING; acceso habitual comprobado con `/comprobar`.
- Algunas herramientas headless conservan la advertencia heredada de cuatro ObjectDB al cerrar; separada de la importación y de los errores de compilación. Las capturas de las descripciones renderizan el mismo widget de tooltip directamente para QA, porque una ventana oculta no siempre recibe hover nativo.

Los tests usan guardados aislados; no se editó ni reinició la partida personal. Se actualizaron sus fixtures de Albor para satisfacer las nuevas entregas y aceptar la dorada antes del descanso/nado. No se eliminó la comprobación de las posadas ni del cruce al Cayo.
