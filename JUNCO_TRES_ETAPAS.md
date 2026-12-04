# Puerto Junco · tres etapas con el estilo aprobado

> Regla vigente del 04/12/2026: Junco y Albor son escenarios completos, sin divisiones interiores. Exploración costera y vistas de acceso actualizadas. Ver PUEBLOS_Y_COSTA.md. Las secciones anteriores que describen tres etapas de Junco son antecedentes reemplazados.

03/12/2026. El creador aprobó la muestra de Etapa 1 y autorizó continuar, corrigiendo el cruce de vallas con las casas. La aventura ahora utiliza tres sectores de Junco, por las referencias de llegada, plaza y muelle. No se trasladan sus contenidos a Albor ni se declara arte final.

## Cámara y casas ocupadas · 04/12/2026

El acceso de prueba ya no fuerza 55° ni 13 m: conserva los valores de la aventura de `jugador.tscn`, verificados en −18° y 8 m. La órbita, rueda y movimiento siguen siendo los originales. La muestra artística independiente de Etapa 1 conserva su encuadre de revisión; para jugar las tres etapas se usa `Probar_Puerto_Junco.cmd`.

La taberna, la herrería y la casa del jefe se recorren entrando a pie, sin carga ni teletransporte de interior. El jefe atiende ahora dentro de su casa; conserva sus encargos y su ausencia/regreso durante el rescate. Su acceso tiene el vano libre, sin el mostrador de la galería anterior. Techo y paredes superiores se retiran al entrar y vuelven al salir. Junco usa un encuadre interior configurable de 35° y restituye el exterior al salir; la taberna de Albor conserva su configuración anterior.

La herrería dispone de suelo de madera visible. Su letrero y tramo alto de chimenea se ocultan desde dentro para no tapar al personaje, y reaparecen al salir. El jefe y el herrero pueden saludar con E mediante el diálogo ambiental existente; son frases provisionales sin premios, forja nueva ni desbloqueos anticipados. Los requisitos de los encargos se mantienen.

Se añade el modelo original `CasaHabitable.glb` y su fuente `arte_fuente/junco_muestra/CasaHabitable.blend`, con muros recortables y mobiliario lateral. `herramientas/blender/construir_casa_habitable_junco.py` reutiliza las primitivas/materiales de la biblioteca aprobada. La exportación completa anterior queda dentro de una función para permitir esa reutilización sin regenerar los otros modelos.

Archivos de adaptación: `edificio_muestra.gd`, `etapa_de_junco.gd`, `junco.gd`, `herreria_costera.gd`, el arranque de ensayo y la escena grande `salbruma.tscn` (solo diálogos de jefe/herrero). El encuadre local de taberna usa una copia de su identidad: conserva cartel/servicio comunes sin cambiar Albor. No se modifican el controlador ni la cámara compartida, estadísticas, premios o formato de guardado.

Pruebas reproducibles en `herramientas/prueba_interiores_junco.gd`; capturas reales desde la cámara jugable en `arte_fuente/junco_interiores/revision/` (exterior habitual y tres interiores). Verificación de este ajuste: 254 comprobaciones sin fallos (29 interiores, 53 tabernas, 78 recorrido, 42 muestra y 52 Bastión), además de movimiento/cámara/agua y entrega Uscita; importación final 0 ERROR/0 WARNING. Se comprueban entrada/salida a pie, E, inclinación y restitución exterior, recorte/restauración de muros/cartel/chimenea y saludo del jefe sin desbloquear misiones. Pruebas sin ventanas visibles ni partida personal. Las capturas/mediciones de la sección histórica inferior corresponden a la entrega previa con 55°.

## Cómo probar

La aventura habitual entra desde el sendero de Bajíos: cruzar el límite antes de Junco produce el fundido y sitúa al personaje en la llegada. Las salidas este/oeste conectan llegada ↔ plaza ↔ muelle con el mismo sistema de transición existente. No hay texto físico de destino entre esas etapas. El rótulo PUERTO JUNCO se reserva al acceso desde Bajíos; el retorno muestra Bajíos de Salbruma. La barca al Bastión conserva su condición de misión, advertencia de peligro, retirada y regreso tras el Capitán.

`Probar_Puerto_Junco.cmd` abre directamente la llegada en una partida de ensayo independiente. No carga ni sobrescribe la partida habitual. Para continuar la aventura guardada, usar su arranque habitual. La muestra original sigue en `Probar_Junco_Etapa1.cmd`.

WASD/flechas, Shift, ratón/rueda, E, I, M y Tab conservan sus funciones. No se agrega otro movimiento ni otra cámara. El ensayo ahora usa el encuadre habitual de aventura descrito arriba.

## Distribución y funciones

| Sector | Composición | Contenido conservado |
| --- | --- | --- |
| Llegada | Casa principal de junco/paja con galería y anexo, dos viviendas secundarias, calle firme y bordes húmedos | Pescador con sus dos encargos, instructor y defensa de entrada |
| Plaza | Taberna grande con mesas y albatros, casa del jefe, viviendas y herrería propia; plaza despejada | Jefe pesquero, tablón, descanso, herrero, clases/estilos y recompensas anteriores |
| Ribera y muelle | Casas de pescadores, almacén, secaderos de redes, dos embarcaderos y barcas | Guardia, dos defensas, siete Klaimyr exclusivos de reconocimiento, emboscada y acceso al Bastión |

Los mismos nodos históricos de NPC, tablón, Defensas y encuentros se recolocan sin renombrarlos ni reparentarlos. Se conservan sus identificadores, entregas, bajas y premios únicos. No se introduce una economía, una forja funcional o nuevas recompensas. El reconocimiento sigue ausente antes de su misión, tiene exactamente siete rivales y el descanso no los repone. La emboscada utiliza sus tres duelos consecutivos y el motor compartido. La taberna conserva la curación gratuita de prueba y la reposición habitual de fauna.

Las tres defensas se ubican en el perímetro y fuera del camino principal. Los siete puntos de reconocimiento quedan fuera de edificios, rocas y empalizadas, comprobados con consultas físicas. El plano local marca las defensas pendientes y la investigación de la emboscada cuando su encargo está activo, además de vecinos, pasos y barca. La brújula toma el eje de la calle de cada sector.

## Vallas, accesos y aislamiento

`separacion_de_vallas.gd` comprueba el tramo completo contra la huella de cada casa, galería, escalera y anexo en su espacio local, por lo que incluye su giro/escala. La muestra original lo aplica antes de colocar cada valla. Las etapas nuevas reservan solares completos y un margen para los servicios; las vallas que invaden esos espacios se omiten. Las vallas colocadas tienen colisión visible. Las calles quedan libres, incluidas las escaleras hacia galerías.

Cada recinto está separado físicamente por 500 m técnicos; estas coordenadas no son distancias del mapa canónico. Solo se dibuja el recinto en el que está el jugador y la cámara jugable limita su alcance a 170 m durante la visita. Así no se ve la etapa siguiente, tampoco orbitando. Los puntos de aparición están separados del disparador de retorno para evitar rebotes. Se reutilizan `paso_con_fundido.gd` y `BoteDeViaje`, sin otro fundido o lógica de transporte.

## Gráficos y biblioteca

Se conserva el estilo aprobado: paja con tallos y borde irregular, madera, junco tejido, galerías sobre pilotes, escala de materiales coherente, arena firme, juncos y vegetación agrupada. Se agregan seis GLB originales a la biblioteca: CasaTaberna, CasaHerreria, Muelle, BarcaCostera, SecaderoDeRed y MesaDeTaberna. Los ocho modelos anteriores siguen reutilizados. No se descargan assets ni se instalan paquetes.

La fuente Blender empaquetada y el generador original incluyen las catorce piezas. Los diez mapas originales de materiales se reutilizan; las imágenes junto a los GLB son las extracciones que Godot genera de esas mismas texturas. No son nuevos paquetes de terceros.

El perfil definido se activa solo en Junco: escala 3D 1, MSAA 4× y ambiente PBR local. Al salir se restauran escala, suavizado, atajos de pixelado, ambiente y alcance anteriores. En los combates de Junco se utiliza el mismo motor/HUD, con arena a escala 1 y el ambiente regional; los demás escenarios conservan su perfil. SSAO permanece desactivado en este perfil por el defecto observado en la muestra. El protagonista, sus armas y animaciones permanecen intactos.

## Guardados

Geografía revisión 4: una posición antigua dentro de Junco se adapta a una aparición segura en llegada/plaza/muelle según su sector anterior. No se cambia el formato de guardado ni se reinicia la partida. El adaptador conserva PV y todos los otros datos del registro; otros puntos de la costa, Riscabruna y el Bastión mantienen sus migraciones previas. Las posiciones nuevas de revisión 4 no vuelven a migrar.

Los servicios conservan sus nodos raíz. La taberna acepta un terreno local opcional para calcular su acceso dentro del recinto; Albor conserva el comportamiento anterior. La curación, guardado dentro de la sala y continuación se verifican en ambas tabernas costeras.

## Archivos y edición

- `mundo/junco/junco.tscn`: tres recintos y sus anclas técnicas, con scripts separados.
- `mundo/junco/junco.gd`: ubicaciones editables de NPC/servicios/defensas, conexiones y perfil reversible. El diccionario Ubicaciones del Inspector indica índice de etapa y posición local.
- `mundo/junco/etapa_de_junco.gd`, `terreno_de_junco.gd`, `ambiente_junco.tres`, `corte_de_galeria.gd`: arquitectura, ambiente, suelo y retirada de cubiertas. Semilla y desplazamientos por casa son editables. Cada inmueble queda bajo Arquitectura y el entorno se agrupa en Vegetacion, Rocas y CercosYOficios. La composición se genera al ejecutar: no se pretende que el editor muestre un escenario horneado.
- `mundo/junco_muestra/modelos/`, `arte_fuente/junco_muestra/Biblioteca_Junco.blend` y `herramientas/blender/construir_junco_muestra.py`: biblioteca compartida original y fuente editable.
- `mundo/junco_muestra/separacion_de_vallas.gd`, `muestra_junco.gd`, `suelo.gdshader`: corrección de la muestra y parámetros optativos de suelo reutilizado.
- `mundo/salbruma/salbruma.tscn`: recurso/instancia de Junco y planta de su taberna. `salbruma.gd`: migración de posiciones. `elementos_de_salbruma.gd`: la composición antigua de casas/muelle queda como alternativa desactivada, sin duplicar edificios.
- `mundo/edificios/taberna_costera.gd`: terreno/acceso optativo; `interfaz/arena_de_combate.gd` y `entorno_de_combate.gd`: acabado contextual. `brujula_de_exploracion.gd`, `mapa_de_salbruma.gd`, `plano_del_refugio.gd`: contexto y marcadores.
- `herramientas/ensayo_junco_tres_etapas.gd`, `prueba_junco_tres_etapas.gd`, `captura_junco_tres_etapas.gd`, `Probar_Puerto_Junco.cmd`: arranque independiente y verificación reproducible. Las herramientas de tabernas, reconocimiento y Bastión ahora comprueban regiones/distancias reales en lugar de coordenadas/cantidades de la distribución antigua.

No se modifica `project.godot`, el Documento Maestro, el movimiento, la cámara compartida, fichas/recompensas o escenas de Albor. No se publica ni se mezcla con otra rama.

## Verificación y capturas

Importación final: **0 ERROR / 0 WARNING**.

78 comprobaciones nuevas, 0 fallos: vallas/solares, entrada, cruce completo de calles caminando, cuatro pasos internos y retornos, aislamiento visual, rótulos, taberna, muelle, siete apariciones, migración y restauración del perfil. Regresión: Bastión 52, tabernas 53, desbloqueos 400, reconocimiento 65 y muestra original 42, todas sin fallos. Movimiento/cámara/agua completados y misión Uscita con siete avances/entrega (`ENCARGO_V2_FINAL: true`). Total de comprobaciones contadas: 690, además de esas herramientas de recorrido/Uscita.

Las capturas en `arte_fuente/junco_tres_etapas/revision/` son renders reales de Godot, no imágenes generadas. Los archivos 02/04/06 corresponden a la cámara jugable; 01/03/05 son vistas de conjunto y 07 es inspección de la taberna. 08 muestra el plano con defensas activas en un progreso de prueba.

Vulkan Forward+, Radeon RX 580, ventana 1600 × 900, escala 3D 1. Treinta muestras por vista: render GPU de 9.39–12.41 ms en vistas quietas de juego/inspección; el plano mide 7.07 ms. Son tiempos de GPU, no FPS completos ni garantía para otra máquina. El coste corresponde a la aventura cargada, por eso no se compara como si fuera la muestra aislada anterior.

Pruebas y capturas sin ventanas visibles ni depurador, con rutas temporales. El aviso histórico de cuatro AudioStream/ObjectDB al cerrar las herramientas de movimiento/desbloqueos continúa siendo QA-03; no se confunde con un error de compilación ni se modifica el audio global para ocultarlo. Los registros nuevos de Junco, tabernas, reconocimiento y captura no presentan errores.

## Próximo paso

Revisar el pueblo jugando con este acceso completo: separación de solares, legibilidad de servicios y viajes con encargos en curso. Luego ajustar por devolución del creador. Albor y un perfil gráfico para todo el acto siguen siendo un frente posterior; este cambio no los rehace por anticipado.

## Aventura completa · 04/12/2026

Junco está integrado en `mundo/salbruma/salbruma.tscn`, la escena que abre el menú normal, junto con Albor actualizado. El lanzador habitual es `Jugar_Proyecto_Emblema.cmd` en la carpeta Emblema. Los accesos Probar son únicamente ensayos independientes: no hace falta usarlos para acceder al pueblo nuevo ni trasladar su progreso a la partida real.

La aventura mantiene las siete misiones de Junco, desbloqueos por entregas, reconocimiento y emboscada del muelle, barca al Bastión compacto y rescate/Capitán. Albor sigue cerrado hasta entregar la cadena completa. Continuar adapta la ubicación del Junco anterior conservando datos del personaje y encargos; no exige reiniciar. La comprobación de integración entra mediante Nueva/Continuar del menú y verifica también una partida antigua y el interior de Albor.

Validación de integración: 33 comprobaciones de aventura por el menú, 399 de desbloqueos y 52 del Bastión sin fallos; primera tanda e investigación completa de Albor terminadas; movimiento/cámara/agua y encargo Uscita completos (ENCARGO_V2_FINAL true), salida 0. Lanzador habitual /comprobar correcto: importación y menú sin errores ni advertencias. QA-03 heredado aparece al cerrar herramientas históricas (objetos de audio), sin errores nuevos de compilación. Todas las partidas usadas son temporales.
