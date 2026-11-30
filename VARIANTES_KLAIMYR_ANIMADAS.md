# Variantes Klaimyr y animaciones

30/11/2026. Continuación elegida por el creador: **variantes Klaimyr y sus animaciones**, después de aprobar los hocicos acortados. Diez copias nuevas con rig reutilizan sus propios estudios; no se reconstruyen como recolores del robusto. Las fuentes estáticas, referencias y mallas de las tres figuras ya jugables permanecen intactas.

## En el juego

Las ocho apariciones existentes de Caleta ahora presentan **siete diseños**. No se añaden enemigos ni se cambian posiciones, radio de población, cápsulas, vida, daño, nivel, encuentros, EXP o requisitos de misión. Reparto visual provisional y editable:

| Punto | Diseño | Arma visual |
| --- | --- | --- |
| 0 y 7 | Robusto 12 aprobado | Manos vacías |
| 1 | Bandido naranja 1 | Tridente |
| 2 | Bandido ocre 2 | Espada |
| 3 | Robusto con espada 4 | Espada |
| 4 | Verde esbelto 5 | Espada |
| 5 | Guerrera azul 6 | Espada |
| 6 | Bandido rojo 7 | Espada |

La emboscada reutiliza el mismo catálogo según sus claves únicas. Elegir un diseño no consume números aleatorios: conserva las tiradas de aparición/Anómalos y las claves de baja. El mismo punto recupera el mismo aspecto al continuar o descansar. No necesita un campo nuevo en el guardado ni modifica la partida personal.

El **capitán sigue siendo el jefe ocre 11**, excluido expresamente del reparto común. El élite oscuro 3 y los jefes verde 8, gris 9 y púrpura 10 están articulados y disponibles en la galería; sus encuentros/roles y fichas no se asignan por inferencia. Los humanos siguen con su combate anterior: las armas nuevas no otorgan estadísticas, habilidades, botín o premios inventados.

## Animaciones

- Copias de 25 huesos: 24 corporales y uno para el arma. Esta se asigna rígidamente a su hueso y no arrastra piel durante la difusión de pesos.
- Reposo, marcha con IK, ajuste de pies al relieve, cola, reacción, derrota y restauración compartidos con el robusto.
- **Espada de una mano:** alzada, corte diagonal y recuperación, con giro de torso y mano libre en guardia. No usa el empuje del tridente ni las animaciones de mandoble/hacha del protagonista.
- **Tridente:** presentación a dos manos, carga y estocada. El agarre se adapta a la altura del tórax y se configura por silueta; los nuevos modelos usan apoyo delantero, mientras el capitán conserva su agarre anterior.
- Los gestos existentes siguen controlando tiempos, contacto único y retorno. No hay otro cálculo de daño en el animador.

Se ajustaron las poses de los cuerpos robustos para mantener las manos/armas delante del torso. Los valores de agarre, alzada/cierre, avance, apoyo y escala de referencia se editan en el Inspector de cada visual. No se cambian la cámara ni las reglas para presentar estas animaciones.

Tres figuras (azul, rojo y púrpura) necesitan pesos anatómicos regionales porque la difusión automática de Blender no encontró una solución completa. Se mantienen todos los vértices sujetos y se separan vientre/brazos; las demás copias utilizan difusión. La ropa pectoral, hombreras, pantalones y armas tienen asignaciones propias. Los pesos se conservan editables y todavía admiten pulido manual.

## Abrir y revisar

Para jugar: cerrar una instancia anterior, abrir el acceso habitual → **Continuar**, seguir la ribera al norte de Junco hasta Caleta y usar **E → Enfrentar Klaimyr**. Si hay bajas guardadas, descansar en la taberna para reponer los comunes. No borrar ni adelantar misiones.

Para revisar las doce figuras enemigas sin tocar la partida: abrir **Ver_Klaimyr_Animados.cmd** en la carpeta del proyecto, o abrir `herramientas/catalogo_klaimyr_animados.tscn` y ejecutar con F6. El catálogo estático habitual conserva sus trece entradas y sus controles.

| Tecla | En la galería animada |
| --- | --- |
| ← / → o selector | Cambiar diseño |
| W | Activar/detener marcha en el lugar |
| G | Guardia |
| J | Ataque según el arma |
| K | Reacción al impacto |
| L / R | Derrota / restaurar pose |
| V / Espacio | Cambiar vista / girar |
| C / F | Equipo / referencia original |
| B | Abrir la copia con rig en Blender |
| P / Esc | Definición del juego / salir |

La galería usa las medidas del estudio para encuadrar las mallas articuladas y evitar una caja exagerada de sus vértices antes del skinning. No inicia misiones ni combate y no guarda una partida.

## Archivos y reproducción

- `arte_fuente/estudios_klaimyr/variantes_jugables/`: diez copias Blender con pesos y JSON de procedencia/SHA-256 de fuente.
- `personajes/modelos/klaimyr/variantes_jugables/`: diez GLB, importadores de color y escenas con parámetros propios.
- `herramientas/blender/preparar_variantes_klaimyr.py`: constructor sobre `rig_klaimyr.py`; recibe identificadores opcionales después de `--`. Solo regenera las copias nuevas, no el robusto, el capitán o el protagonista.
- `personajes/figura_klaimyr_armado.gd`: animador común espada/tridente. `FiguraCapitanOcre` mantiene su identidad heredándolo.
- `personajes/catalogo_variantes_klaimyr.gd` y `modelos/klaimyr/asaltantes_variados.tres`: selección estable por punto, con lista editable.
- `personajes/asaltante_klaimyr.gd`: delega selección visual antes de la inicialización original de CriaturaDePrueba. El capitán desactiva esa selección.
- `herramientas/catalogo_klaimyr.gd`: modo de galería animada opcional; el modo estático conserva su comportamiento.
- `herramientas/prueba_variantes_klaimyr.gd`: poses de las diez figuras, agarres, encuentros reales de espada/tridente, baja/EXP/continuación/reposición y controles de galería.

Regenerar reemplaza las copias y sus GLB: conservar aparte cualquier retoque manual. El actualizador de hocicos también contempla estas nuevas copias para futuros ajustes, sin acortamiento acumulativo. Las cifras de referencias/fuentes históricas siguen en sus informes; esta tanda no cambia esas fuentes.

## Estado

Integración para prueba, pendiente de revisión del creador del movimiento. Retopología/UV finales, dedos, pesos y ropa mantienen su pulido pendiente. Los jefes/élite preparados esperan rol y ficha; no se migraron encuentros humanos a v2. Sin assets externos, instalaciones, cambios de escenas grandes/project.godot o publicación remota. Capturas y registros en `../VariantesKlaimyr`.

## Verificación

- **189/189** en GPU: diez rigs/poses/agarres, independencia, adornos forzados al aparecer, siete diseños en ocho puntos, reglas/cápsulas, selección sin azar, encuentros E con espada/tridente, contacto por el flujo anterior, bajas, avance único, continuar, reposición estable y galería.
- **18/18** del control independiente de la galería; orientación frontal y vistas encuadradas, W/G/J/L/R. Catálogo estático **109/109**, robusto **27/27**, capitán **36/36** y ciclo real de Caleta/audio **54/54**.
- Desbloqueos **369/369** en partida temporal. La herramienta headless anterior mantiene su advertencia conocida de cuatro ObjectDB al cerrar; no presenta los errores de medición de piel encontrados durante esta revisión.
- Movimiento/cámara/agua y encargo Uscita con ocho encuentros y entrega completos en GPU; sin errores. Importación y accesos de juego, catálogo estático y galería animada comprobados.
- Diez copias con 25 huesos y cero vértices libres; hashes de fuentes comprobados. Fuentes originales, referencias y GLB previamente jugables sin cambios.

Se detectó que el adorno Anómalo intentaba hornear una piel antes de su registro en el render. Las figuras Klaimyr ahora ofrecen una caja de referencia local en reposo, calculada desde su fuente y configurable en el visual. RasgoAnomalo la utiliza al aparecer, sin depender de un cuadro dibujado. No cambia probabilidades, recompensa, paleta ni diseño del adorno. Se comprueba forzándolo antes del primer dibujo en las diez variantes y el robusto. Los modelos sin este contrato conservan su medición anterior.

La inspección gráfica complementa las comprobaciones de huesos: se revisan piel/prendas en marcha, posición de manos delante del torso, anticipación/corte/estocada y derrota. Los tres pesos regionales y los dedos siguen admitiendo refinado; no se declara que tener rig equivalga a arte final aprobado.


## Actualización posterior: combate compartido

Tras esta integración visual, el creador aprobó la ficha provisional de los comunes. Caleta y emboscada usan ahora v2, conservando estos diseños y gestos; el capitán mantiene su ficha anterior. El alcance y las pruebas vigentes están en ASALTANTES_V2.md. Las afirmaciones anteriores de estadísticas/combate conservados describen la entrega visual previa.
