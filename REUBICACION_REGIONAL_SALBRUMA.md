# Reubicación regional de Salbruma

**Actualización vigente 02/12:** el rediseño acordado ya está aplicado en REDISENO_DE_RECORRIDOS_SALBRUMA.md. Reemplaza las posiciones anteriores y el acceso a pie de Junco a Caleta: ahora se embarca en el muelle. Se conservan claves, premios y las dos visitas al Bastión.

02/12/2026. Implementación autorizada por el creador a partir del mapa original del Acto 1, anexo del Maestro v66, ya cotejado en CorreccionesCostaCombate. Se modifica la geografía de trabajo del recorrido existente, sin ampliar hacia Riscabruna ni cambiar el Documento Maestro.

## Disposición vigente

| Lugar | Centro anterior X/Z | Centro actual X/Z |
| --- | --- | --- |
| Puerto Junco | 74 / 29 | 74 / 29, conservado |
| Puerto Albor | 84 / −161 | 0 / −161: noroeste de Junco |
| Cayo de Salcristal | 112 / −186 | 34 / −120: sur de Albor |
| Sendero de los Faros | 36 / −140 | −32 / −150 |
| Gruta olvidada | 24 / −147 | −54 / −163: al noroeste del sendero |

Las coordenadas son ajustables en el trazado/escena y sirven al prototipo; no convierten el mapa ilustrado en una escala métrica definitiva. Albor conserva distancias entre casas, taberna, mercader, instructor y habitantes. El patio del líder se mueve con el pueblo; testigo, nota, sicario, arena y Krabchios se trasladan con el Cayo. Sus claves persistentes y misiones se conservan.

El río mantiene la ribera de Junco y el acceso de Caleta y gira hacia el oeste aguas arriba. El codo usa distancia a la curva para conservar su ancho físico. Un ensanche rodea el Cayo con agua en todo su perímetro; sigue siendo accesible por bote y nado. La isla conserva su tamaño. El muelle de Albor y su barca de salida miran el trayecto hacia el sur; entrada y retorno siguen usando el mismo fundido.

Marismas → Faros → Albor tiene un sendero firme de unos 121 m en el tramo superior, con ascenso/descenso gradual. Se adapta el llano urbano y su orilla, el acceso al patio, el desvío y el umbral de la gruta. La gruta ya no depende de una altura antigua escrita a mano: sus disparadores se ajustan al suelo real. La pendiente máxima muestreada del sendero es aproximadamente 28,5 %; la caminata se prueba sin saltar ni nadar.

El mapa M y la brújula usan los destinos físicos actuales. Se añaden las marcas de Cayo y Gruta, se evita dibujar relieve fuera del terreno y el patio del profeta se reconoce como Albor también para los fondos de combate. Caleta/Campamento/Bastión conservan sus recintos separados y transiciones; sus marcas regionales acompañan el río, no sus coordenadas técnicas distantes.

## Continuar una partida anterior

No hace falta empezar de nuevo. El guardado registra una revisión geográfica local de Salbruma. Si falta, las posiciones antiguas de Albor y Cayo se trasladan con su desplazamiento relativo; las de Faros se proyectan al camino nuevo y las de la gruta se apoyan en su nuevo piso. Junco y el ramal aislado del Bastión no se desplazan. La operación usa una copia de los datos y no modifica el archivo al leerlo. Guardar incorpora la revisión para evitar un segundo traslado.

Se mantienen PV, equipo, experiencia, dinero, bajas y misiones. La recuperación preexistente de premios históricos sigue usando sus recibos, sin duplicación. Albor exige las siete entregas de Junco: se reubican recinto, colisión, aviso y recuperación exterior de una partida antigua que todavía no tenga permiso. Viajar al Cayo sigue requiriendo aceptar su misión; no se adelantan ofertas ni comercio.

## Archivos

- `mundo/salbruma/salbruma.tscn`: posiciones de poblados, servicios, botes, llegadas, fauna, arena, gruta y admisión; se modifica esta escena grande.
- `trazado_salbruma.gd`, `terreno_salbruma.gd`, `elementos_de_salbruma.gd`, `intriga_de_albor.gd`: cauce, terreno, senderos, decoración y personajes vinculados.
- Nuevo `mundo/salbruma/salbruma.gd` con revisión geográfica y adaptación local; `nucleo/guardado.gd` incorpora una llamada opcional para que la escena adapte sus propios datos antes de restaurarlos.
- `interfaz/mapa_de_salbruma.gd`: marcas y encuadre del mapa.
- Nueva prueba regional y herramientas existentes de Albor, investigación, natación, admisión y desbloqueos actualizadas a los puntos nuevos. Estado, LEEME, pendientes y registro actualizados.

Sin cambios a project.godot, modelos aprobados, reglas de combate o clase; sin paquetes/assets externos, partida personal, Documento Maestro ni remoto. Terreno y distancias de aproximación son composición de prototipo, no arte final. Siguen pendientes aislamiento del resto de etapas, poblados finales, montañas/Riscabruna y buceo.

## Verificación

Pruebas automatizadas sin ventanas del juego/editor/depurador, con guardados temporales. Incluyen recorrido físico por los Faros, natación real hacia el Cayo, viaje de ida y vuelta, recolección y cinco duelos de Krabchio, entrada física hasta el fondo de la gruta, investigación completa hasta el profeta, comercio, desbloqueos, partidas históricas y dos visitas al Bastión. Resultados finales en el registro y estado de esta entrega; logs en ../ReubicacionRegional.

Se inspecciona además `../ReubicacionRegional/relieve_actual.png`, calculado por el mismo mapa del juego. Es una vista del relieve, no una captura nueva de la cámara de juego. La lectura visual final durante el juego queda para la prueba manual del creador.

Cierre verificado sin ventanas: importación 0 ERROR/0 WARNING; 719 comprobaciones sin fallos (reubicación/migración 44, admisión/inventario 70, vida/equipo/natación 43, desbloqueos 400, comercio 36, ramal Bastión 69 y reconocimiento 57). Primera tanda de Albor completa —botes, arena, cinco Krabchio y gruta— e investigación completa del profeta aprobadas. Movimiento/cámara/agua y encargo Uscita terminaron con salida 0; ENCARGO_V2_FINAL: true. Relieve calculado inspeccionado, sin afirmar una captura nueva de cámara. Solo las tres herramientas históricas de Albor/investigación/natación conservan el aviso de cuatro ObjectDB al cerrar (QA-03); sin errores de scripts/recursos en los registros finales. Partida personal y remoto intactos.
