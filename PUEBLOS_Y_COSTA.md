# Pueblos completos y continuidad gráfica de la costa

**Actualización vigente · 09/12/2026:** Albor gana 16 % de separación en X y 12 % en Z, sin nuevas viviendas ni cambios de tamaño de modelos. Suelo, vecinos, conexiones, vista y guardado se adaptan juntos. El ayuntamiento tiene techo completo con corte solo al entrar. El descanso cura y la fauna reaparece mediante cuentas individuales de 180 segundos. Ver [CORRECCIONES_COSTERAS_20261209.md](CORRECCIONES_COSTERAS_20261209.md).

04/12/2026 · Godot 4.7.2 / Forward+.

Corrección posterior vigente: CONTINUIDAD_RIBERAS_Y_BASTION.md. Tierra continua hasta los muelles, río con ribera opuesta, vista de regreso a Bajíos y accesos sin arcos. Sustituye la presentación insular y los marcos de la primera entrega.

Actualización posterior: ARENA_FACHADAS_Y_BARCAS.md. Junco usa límite punteado sin nombre en el piso al ingresar; fachadas completas desde fuera y barcas físicas para el viaje al Bastión. La paleta de arena y la decoración de regreso se comparten con Bajíos.

Última corrección de acceso: CIERRE_ACCESO_JUNCO.md. La vista exterior de Junco queda cerrada por rocas bajas y bloqueo técnico autorizado, con un único paso frente al punteado y separación de los árboles.

## Regla vigente

El creador pidió que los pueblos pequeños se recorran dentro de una misma etapa, con acceso a escenario completo y una vista anticipada desde la exploración. Este pase abarca **Junco, Albor y la exploración costera**. Riscabruna queda para una revisión propia, según la elección explícita del creador. Esta decisión sustituye la división anterior de Junco; no cambia las etapas de Bajíos ni las reglas de otros escenarios.

- Junco es un único recinto. Llegada, plaza y muelle siguen como grupos de composición y edición, conectados por un mismo suelo y camino. No hay disparadores, fundidos, teletransportes ni rótulos entre esos barrios.
- Albor conserva sus cinco viviendas, taberna, mercado, patio del líder y muelle, dentro de un recinto completo. Su distribución no se copia de Junco.
- Los accesos exteriores tienen nombre de destino sobre el suelo antes del límite, fundido y aparición separada del retorno. Junco vuelve a Bajíos; Albor vuelve al Sendero de los Faros o, tras sus siete encargos, comunica con Praderas de Piedra rumbo al Bardo y la montaña. La barca de Albor mantiene la conexión bidireccional con el Cayo, y la de Junco con el Bastión.
- Desde el camino se ve arquitectura del pueblo, derivada de sus modelos reales. Es una vista decorativa: no duplica habitantes, interactuables, colisiones, botín ni lógica de misión. Al entrar se recorre el escenario completo.

## Exploración

El continente usa resolución definida y el mismo ambiente de los pueblos. Suelo con textura original, arena costera y senderos legibles sobre las máscaras existentes; roca en pendientes e iluminación suave. Agua con transiciones de profundidad y oleaje fino, manteniendo ondas y salpicaduras. Árboles, juncos y rocas reutilizan la biblioteca original aprobada. Puentes y construcciones costeras reciben materiales básicos coherentes.

Se conservan la malla y la colisión del continente, sus senderos, manadas, siete Krabchio, secretos, cofres, movimiento, natación, cámara y combate. El terreno de Albor reproduce la misma geometría local en el recinto; Junco utiliza un suelo continuo entre sus barrios. El relieve de Albor continúa fuera del recinto; sus límites jugables son rocas y cercos visibles, con el acceso libre junto al sur del patio y una salida al norte entre viviendas, habilitada por la cadena de Albor. No se incorporan paquetes, descargas o arte de terceros. Es un pase revisable de coherencia visual, no arte final.

## Misiones y guardados

Se conservan IDs, requisitos, recompensas únicas, NPC y rutas persistentes de las siete misiones de cada pueblo. Los actores y puntos de interacción se reubican, sin copiar sus sistemas. La investigación reconoce el regreso al Junco actual y el escenario de Albor; el Cayo y sus pruebas siguen en su ubicación existente. El rescate consulta el volumen actual del pueblo al regresar, evitando conservar una referencia al volumen anterior.

Geografía revisión **5** adapta posiciones guardadas de los tres recintos antiguos de Junco al pueblo unificado y las posiciones antiguas de Albor al recinto nuevo. Conserva datos del personaje y el avance; las posiciones de la revisión 5 no se vuelven a trasladar. El suelo de Albor se prepara antes de restaurar al jugador. No se toca el archivo personal para hacer estas pruebas.

El sistema compartido de pasos conserva una entrada pendiente mientras termina el margen breve de cierre de un diálogo. Así no se pierde el cruce del límite si ambos eventos coinciden; un intento cancelado no se repite automáticamente. Los puntos de retorno siguen separados para evitar rebotes.

## Abrir y editar

Usar **Jugar_Proyecto_Emblema.cmd**, en la carpeta Emblema, y elegir Continuar o Nueva partida. Los accesos Probar siguen siendo partidas de ensayo independientes. El de Junco ahora abre el pueblo completo.

`mundo/junco/junco.tscn` conserva Llegada, Plaza y Muelle como grupos, separados 42 m de composición en vez de los 500 m técnicos anteriores. El nombre de compatibilidad `etapas` en algunas herramientas no implica etapas jugables. `mundo/albor/albor.tscn` expone su recinto y desplazamiento técnico. Las posiciones aisladas no representan distancias de la geografía canónica.

Los planos locales muestran cada pueblo entero y sus habitantes, servicios y salidas. Las referencias del mapa del acto conservan sus posiciones geográficas; no dibujan las coordenadas técnicas aisladas como si fueran kilómetros del recorrido.

## Archivos principales

- Pueblos: `mundo/junco/junco.gd`, `junco.tscn`, `etapa_de_junco.gd`, nuevo `terreno_del_pueblo.gd` y `suelo_del_pueblo.gdshader`; `mundo/albor/albor.gd`, nuevo `terreno_del_recinto.gd` y ajuste de su shader de suelo.
- Reutilización: `mundo/pueblos/presentacion_de_pueblo.gd`, `mundo/paso_con_fundido.gd`, `mundo/acceso_de_ciudad.gd`, `mundo/perfil_visual_regional.gd`.
- Costa: `mundo/costa/` (acabado, suelo, agua, pasto y paleta compartida), materiales y geometría visible en `elementos_de_salbruma.gd` / `pasto_de_salbruma.gd`.
- Integración: `mundo/salbruma/salbruma.tscn` cambia referencias de shaders y agrega el controlador de acabado; `salbruma.gd` adapta geografía; `intriga_de_albor.gd` adapta sus posiciones y comprobaciones regionales; `rescate_de_junco.gd` consulta el volumen vigente.
- Orientación: `interfaz/plano_del_refugio.gd`, `brujula_de_exploracion.gd`.
- Revisión: nuevas herramientas `prueba_pueblos_unificados.gd` y `captura_pueblos_costa.gd`, actualización de ensayos y comprobaciones de misiones/migración. El nombre histórico de prueba_junco_tres_etapas delega en la prueba vigente.

Capturas reales en `arte_fuente/pueblos_costa/revision`: accesos de Junco/Albor desde el camino, pueblos completos en vistas de inspección, cámara jugable de Junco, Bajíos, Marismas y Faros, y plano completo. Las imágenes de inspección no son el encuadre habitual de juego. Todas se obtienen sin ventanas visibles ni depurador. Fuentes artísticas: biblioteca original `arte_fuente/junco_muestra`, sus modelos y texturas ya aprobados. Sin cambios en project.godot ni Documento Maestro.

## Verificación de cierre

834 comprobaciones contadas sin fallos: pueblos unificados 41, Nueva/Continuar y migración 33, tabernas 53, tienda 36, interiores 29, desbloqueos 399, primera tanda de Albor 87, intriga 104 y Bastión 52. Se verifican acceso/retorno en ambos pueblos y Praderas, recorrido a pie sin fundidos interiores, servicios, siete Krabchio, rescate/Capitán y cierre de la investigación. La partida antigua dentro de Albor se migra y recupera su interior, vida y equipo; Junco conserva progreso parcial y experiencia.

Movimiento/cámara/agua y misión de Uscita completos, ENCARGO_V2_FINAL true, salidas 0. Importación final sin ERROR/WARNING y lanzador habitual /comprobar correcto. Se conserva QA-03, el aviso de objetos de audio al cerrar algunas herramientas históricas; no es un fallo nuevo de compilación o recorrido. Las capturas reales de esta entrega se revisan con la RX 580 y Vulkan, sin prometer FPS a partir de vistas quietas.
