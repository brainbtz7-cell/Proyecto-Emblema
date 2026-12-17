# Profeta y bardo por sus imágenes aprobadas · 01/12/2026

**Actualización · 17/12/2026:** nuevos Bardo/Profeta recibidos y Krabchio propios incorporados; [guía y verificación vigentes](BARDO_PROFETA_KRABCHIO_MESHY_20261217.md). Las descripciones de modelos y rigs inferiores corresponden a la entrega histórica.

Continuación vigente 03/12/2026: encuentro del Bardo integrado en Praderas y dos canciones jugables con +1 provisional aprobado. Ciudad caprina y retorno por la Gruta incorporados. Ver RISCABRUNA_Y_BARDO.md; las restricciones históricas de galería y encuentro sin campaña que siguen abajo pertenecen a la primera entrega.

## Dirección y alcance

El creador entregó y aprobó expresamente Falso Profeta.png y Bardo viajero con laúd y sombrero púrpura.png. Son las referencias rectoras de estas dos adaptaciones originales. La aprobación corresponde a las imágenes: los modelos 3D son una primera adaptación para revisión, no arte final aprobado. No se reutiliza una lámina equivocada ni se convierte un aldeano aviario en el bardo humanoide de la imagen.

El profeta reemplaza su figura genérica en el encuentro existente de Puerto Albor. Por elección explícita del creador, el bardo queda como modelo y escena de encuentro preparados para Praderas de Piedra: no se amplía el mapa ni se adelanta su aparición a otro pueblo. La identidad y afiliación del profeta, el nombre/raza narrativa del bardo y los valores/nombres finales de sus dos canciones siguen abiertos.

## Modelos y presentación

- **Profeta:** capucha abierta con volumen y grosor, rostro negro sin rasgos, ojos rojos emisivos, cuello cubierto, sotana oscura, estolas carmesí, sobrecapas, puños huecos, guantes, botas y ornamentos dorados simplificados desde la referencia. Se corrigieron hueco del cuello, bordes flotantes y proporción de la capucha durante la revisión.
- **Bardo:** rostro visible con nariz, párpados, cejas, bigote/perilla y mechones; sombrero púrpura de ala curva, pluma continua arqueada, jubón granate, capa azul petróleo, mangas de lino, faja/bolso, botas y laúd con caja, boca/roseta, mástil, clavijas, trastes y seis cuerdas. Se ajustaron mangas/faja, contorno de botas y agarre del instrumento.
- Cada modelo usa **21 huesos**, compatible con FiguraHabitante para reposo, mirada, parpadeo y marcha. Las partes de la capucha/rostro del profeta no se descubren al parpadear. El laúd acompaña la mano derecha. El modelo exportado une las piezas para reducir nodos; la fuente Blender conserva prendas y adornos separados.
- Fuentes: arte_fuente/profeta_y_bardo/{profeta,bardo}.blend. Las dos PNG se conservan sin cambios en referencias/, con SHA-256 cotejado contra los archivos entregados y registrado en procedencia.json. No se regeneran los otros personajes.
- Modelos de juego: personajes/modelos/profeta_y_bardo/{profeta,bardo}.{glb,tscn}. Materiales básicos propios; no hay assets externos ni texturas descargadas.

## Integración del profeta

intriga_de_albor.gd permite indicar una escena visual opcional al crear un rival. Solo el profeta recibe la nueva escena y conserva el nodo Modelo y su identidad/ruta. El sicario mantiene su presentación anterior. No cambia la escena grande salbruma.tscn.

FiguraProfeta implementa los contratos visuales que GestosDeCombate ya admite: preparar_golpe, poner_guardia, preparar_postura y recibir_impacto. Usa huesos de brazos/tórax y vuelve al reposo; no agrega poderes, efectos de estado, armas ni reglas. El encuentro mantiene **22 PV, daño 5, máximo 15 turnos y motor legacy**. Su migración a v2 requiere la ficha correspondiente y continúa pendiente en COM-01. Se conservan confrontación, retirada/reintento, victoria, desaparición y cierre con La Voz, y la posterior apertura del comercio.

## Encuentro preparado del bardo

personajes/encuentro_bardo.tscn aporta el actor reutilizable con modelo, colisión de apoyo, zona E y misión requerida Desentraña los misterios de la montaña. Antes de su misión permanece oculto. Debe colocarse en el punto de Praderas aprobado cuando se construya ese tramo; hoy no hay instancia en la campaña.

El diálogo de prueba resume únicamente lo definido: soñó la Tableta desde ese lugar, vino por esa visión y reconoce la Marca. Ofrece Acompañame / Ahora no. Aceptar activa seguimiento por huellas; el cuerpo se apoya en el suelo, evita avanzar a vacíos/escalones altos y no bloquea al personaje o a la cámara. Distancia, rapidez y separación de huellas son editables. Ahora no permite reconsiderar en este prefab de prueba; no define una consecuencia narrativa permanente.

El actor publica unido/posición mediante a_diccionario y desde_diccionario y pertenece a persistentes, para el guardado por escena cuando quede colocado. Se comprueba su restauración, no se declara resuelto el traslado global de compañeros entre futuras escenas. El encuentro no otorga turno, PV propios de combate ni bonos inventados. Las dos canciones definidas (Iniciativa o Ataque, una activa y elegida fuera del combate) quedan pendientes de sus cifras y de su integración; no se ofrecen botones de habilidades sin efecto.

## Abrir y revisar

- En campaña, el profeta usa el nuevo modelo al activarse El rostro del engaño; también al continuar una partida con ese encuentro pendiente. No se reinicia el progreso ni se repone un profeta ya vencido.
- Para comparar ambos en Godot, abrir herramientas/galeria_profeta_bardo.tscn y ejecutar esa escena manualmente. Es una galería sin Jugador ni guardado de partida; no cambia la escena inicial.
- Los renders de revisión están en ../ProfetaYBardo/{profeta,bardo}_{frente,tres_cuartos}.png. Son vistas de Blender en CPU, no capturas de la cámara del juego. Se generaron sin ventanas de Blender, juego, editor o depuración.

## Verificación

- **23/23** comprobaciones nuevas: modelo propio del profeta en el encuentro real, 21 huesos por figura, escalas, pesos de todos los vértices, ausencia de colisiones añadidas, ataque/guardia/reacción visual y reposo sin mover el cuerpo físico. Bardo: bloqueo por misión, E/sueño, posponer/aceptar, seguimiento con apoyo, recuperación de la referencia al jugador, restauración de estado y rechazo de datos inválidos. Prueba del seguimiento sobre suelo aislado, sin añadir el personaje al mapa de campaña.
- **Investigación completa de Albor aprobada**: testimonios, cuerpo/nota, sicario, acompañamiento del jefe, confrontación y victoria del profeta, retirada/reintento, desaparición/cierre y misión siguiente. El modelo no altera el desenlace.
- **369/369** desbloqueos de misiones. Movimiento/cámara/agua y encargo Uscita con ocho combates/entrega completados, salida 0 y ENCARGO_V2_FINAL: true.
- Importación final Godot 4.7.2 sin ERROR/WARNING; prueba nueva sin errores/avisos. Galería comprobada en headless con --sin-guardado, salida 0. Las herramientas anteriores de investigación, misiones y encargos conservan el aviso heredado de cuatro ObjectDB al salir (QA-03).
- Cuatro renders CPU inspeccionados (frente y tres cuartos de ambos), con correcciones de cuello, puños, ribetes, pluma, mangas, faja, botas y agarre del laúd. Fuentes de imágenes cotejadas por SHA-256. Fuentes Blender con 131 piezas/39.908 vértices para profeta y 219 piezas/52.743 vértices para bardo; exportación articulada unida, sin regenerar otros modelos.

Registros en ../ProfetaYBardo. Renders corresponden a Blender; no se ejecutaron pruebas con ventanas de juego o depurador.

No se cambia el protagonista aprobado, sus armas, movimiento/cámara, equipo/tienda, terreno, misiones ni project.godot. No se modifica el Documento Maestro, la partida personal o el remoto. Permanecen abiertos retopología/UV finales, refinado artístico del parecido y pesos finos de ropa/dedos; no se presenta esta primera versión como aprobación del creador.
