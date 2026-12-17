# Apariciones previas del Bardo y hombros del instructor

**Actualización · 17/12/2026:** nuevos Bardo/Profeta recibidos y Krabchio propios incorporados; [guía y verificación vigentes](BARDO_PROFETA_KRABCHIO_MESHY_20261217.md). Las descripciones de modelos y rigs inferiores corresponden a la entrega histórica.

05/12/2026. El creador solicita corregir los hombros del albatros e introducir al Bardo antes de su encuentro camino a Riscabruna. Se conserva el reclutamiento original y su efecto en combate.

## Secuencia incorporada

1. **Primera visita a Junco:** el mismo Bardo está junto al pescador de «Pesca bajo asedio», orientado hacia él y gesticulando. Al aproximarse el protagonista, lo saluda automáticamente, hace un gesto y camina para retirarse. Tras recorrer su ruta se desvanece brevemente como actor; no hay fundido de pantalla, traslado del jugador ni cambio de escenario. El saludo se registra una vez y no acepta ni altera el encargo del pescador.
2. **Rincón musical del bosque:** después del saludo aparece sentado en un tronco con su laúd. Ubicación confirmada por el creador: una arboleda lateral del camino entre Junco y Albor. Coordenada regional de prueba `(-24, -2)`, ajustable al revisar la composición. Tronco físico y árboles del catálogo local, separados del sendero. Rasgueo, mano sobre el mástil, respiración y movimiento de cabeza. E permite una charla breve; no ofrece compañía ni beneficios de combate en esta aparición.
3. **Camino a Riscabruna:** al iniciarse «Misterios de la montaña», se retira la aparición musical y el Bardo vuelve al punto original de Praderas. Conserva presentación, posibilidad de posponer, compañía, seguimiento, reunión tras viajes y selección de una canción: +1 Iniciativa o +1 Ataque. Haber visto los encuentros ambientales no es requisito nuevo para progresar.

Se utiliza **un solo actor persistente**, con el mismo nombre de nodo `Bardo`. Las dos representaciones se alternan; el laúd musical no crea otro compañero. La escena de encuentro preparada fuera de Salbruma conserva su comportamiento original, porque las apariciones se instalan solo en la aventura.

## Música y configuración

Frase original provisional de 16 segundos, generada localmente con cuerdas pulsadas y tarareo sintetizado sin letra. No es una grabación de un cantante ni una canción definitiva del personaje. Se reproduce en bucle únicamente cerca del rincón: volumen base -23 dB, alcance 16 metros, atenuación por distancia **horizontal al protagonista**. Saltar o acercar la cámara no aumenta el volumen. Se silencia lejos, durante diálogos/menús/combate y al habilitarse el encuentro definitivo. Las pruebas automáticas conservan `Sonido.silencio`.

Editar `personajes/apariciones_del_bardo.tscn` y su script para posición del bosque, radio de saludo, rapidez/tiempo de salida, textos, volumen y alcance. La ruta local de Junco queda declarada en el mismo controlador; no modifica el terreno ni las ubicaciones de sus habitantes. Descenso al sentarse, ritmo/amplitud de rasgueo y ajuste de muñeca/mano son propiedades de `figura_bardo_musical.gd`.

Los saludos y la frase musical son propuestas de prueba, sin nuevas revelaciones de lore, recompensas, misiones o letras canónicas. No se modificaron agua, combate, cámara, mapas regionales ni documentos maestros.

## Hombros del instructor

Copia propia del albatros mostaza: mangas con hombro redondeado, canesú que cierra el borde superior del chaleco y pesos de unión al tórax/brazo. Ambos instructores la usan mediante su propiedad `modelo_visual`; conservan 21 huesos, escala, colisión y entrenamiento. No se modifica el mostaza original utilizado por otros vecinos ni las láminas aprobadas.

## Guardado y compatibilidad

El diccionario existente del Bardo incorpora `apariciones.saludo_junco` y `apariciones.saludo_bosque`; siguen guardándose compañía, posición y canción como antes. Continuar después de saludar no repite el evento inicial. Si se guardó durante su despedida, la siguiente carga lo sitúa en el rincón musical, evitando repetir la conversación.

Partidas anteriores que ya iniciaron el encargo del pescador omiten la falsa primera visita y permiten la aparición del bosque. Si ya estaba disponible el encuentro de Praderas o el Bardo estaba unido, prevalece ese progreso: no se retrocede la historia ni se crea un segundo acompañante. Sin modificar la partida personal durante las pruebas.

## Devolución posterior: rostro del Bardo

El creador observa nariz plana y aspecto de plastilina. Se revisó la lámina aprobada del viajero: nariz, pómulos y mandíbula pasan a una superficie continua, con puente/punta nasal legibles y fosas apoyadas en la piel. Párpados, cejas, bigote y labio inferior más finos y ajustados al rostro. Se compararon frente, tres cuartos y perfil antes de cerrar la proporción; no se declara parecido final aprobado.

Actualizados el modelo normal y su copia musical. El refinador sustituye únicamente las piezas faciales de la fuente editable: comprueba la misma firma de vértices del cuerpo y las mismas matrices de sus 21 huesos. Ropa, instrumento, accesorios y referencia aprobada conservados; el Profeta no se regenera. `refinado_rostro.json` registra la comprobación y la procedencia actualiza el recuento de la malla. La afirmación anterior de fuentes base intactas corresponde a la preparación inicial de copias; esta revisión facial posterior está expresamente solicitada.

Corregida también la selección del instrumento en el generador musical: el prefijo «Puente» podía capturar «Puente_de_nariz». Se exige además que la pieza pertenezca originalmente a la mano que lleva el instrumento, excluyendo la cabeza. La nueva nariz integrada ya permanece en Cabeza; el filtro conserva esa separación al reconstruir copias futuras.

Edición: `herramientas/blender/construir_profeta_y_bardo.py`, función `rostro_bardo`, contiene perfiles de cabeza/nariz y rasgos. `refinar_rostro_bardo.py` aplica solo esa parte al Blender existente; después `preparar_instructor_y_bardo_musical.py` actualiza la copia sentada. Vistas en `../EncuentrosBardo20261205/rostro_refinado_frente.png`, `rostro_refinado_tres_cuartos.png` y `rostro_refinado_perfil.png`. Son renders de revisión de Blender.

## Archivos

| Archivo o carpeta | Uso |
| --- | --- |
| `personajes/apariciones_del_bardo.gd`, `.tscn` | Secuencia ambiental, rincón, salida y música localizada. |
| `personajes/encuentro_bardo.gd` | Integración opcional y guardado de apariciones; compañía original conservada. |
| `mundo/salbruma/salbruma.gd` | Instala el controlador en el Bardo existente; escena grande sin editar. |
| `personajes/figura_bardo.gd`, `modelos/profeta_y_bardo/bardo.tscn` | Conversación y saludo sobre el animador compartido. |
| `personajes/figura_bardo_musical.gd`, `modelos/profeta_y_bardo/bardo_musical.*` | Copia de 24 huesos con laúd y apoyos; pose sentada y manos. |
| `personajes/modelos/habitantes/animados/instructor_albatros.*`, `instructor_de_estilos.gd` | Copia refinada y selección de visual. |
| `arte_fuente/servicios_pueblos/instructor_albatros.blend`, `bardo_musical.blend`, `adaptaciones.json` | Fuentes editables y procedencia; originales intactos. |
| `herramientas/blender/preparar_instructor_y_bardo_musical.py` | Reconstrucción acotada de ambas copias. |
| `sonido/bardo_laudy_tarareo.wav`, `herramientas/generar_cancion_bardo.py` | Música original provisional y generador reproducible. |
| `herramientas/prueba_apariciones_bardo.gd` | Secuencia, manos, audio, migración y compañía. Exporta opcionalmente vértices deformados por CPU para revisar poses. |
| `herramientas/blender/renderizar_poses_bardo_instructor.py` | Imágenes de esos vértices, con Blender en segundo plano. |

La auditoría de pueblos cuenta al Bardo como aparición, separado de los 24 residentes. La prueba histórica de Riscabruna prepara ahora las entregas lejos del portal de la Gruta: activarlo con el personaje encima iniciaba un viaje durante la preparación de la prueba. Las condiciones del portal y de las misiones no cambian.

## Probar

Abrir **Jugar_Proyecto_Emblema.cmd**. En una partida nueva, llegar a Junco y acercarse al Bardo junto al pescador; después buscarlo en la arboleda del desvío hacia Marismas/Albor. E permite hablar cuando está sentado. El tercer encuentro conserva la progresión posterior a los siete encargos de Albor. Las partidas avanzadas mantienen su etapa narrativa.

Godot se usa exclusivamente sin ventana para verificar; no se abre el depurador. Las imágenes en `../EncuentrosBardo20261205/Poses/` son renders Blender de las mallas deformadas medidas en Godot, **no capturas del juego**. Siguen pendientes la revisión artística jugando, composición del rincón y aprobación de música/textos.

Verificación de cierre ampliada tras el rostro: **189 comprobaciones sin fallos** —32 de apariciones/continuidad/pose, 34 del instructor, 100 de Riscabruna/canciones/pasaje y 23 de modelos/encuentro preparado—. Importación sin errores ni advertencias, movimiento/cámara/agua y encargo del pescador completos (`ENCARGO_V2_FINAL: true`). La herramienta histórica del encargo conserva el aviso de cuatro ObjectDB al cerrar, registrado en QA-03; las pruebas nuevas no presentan errores ni advertencias. La prueba anterior que esperaba al Bardo invisible durante Albor comprueba ahora su aparición en el bosque sin reclutar; el encuentro preparado separado sigue oculto hasta su requisito. No se declara una revisión gráfica nueva en Play Mode.
