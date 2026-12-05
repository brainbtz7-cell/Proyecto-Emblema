# Población y progresión de Salbruma · 29/11/2026

## Resultado y alcance

Continúa la ruta existente: Bajíos, Junco, Caleta, Marismas, Sendero de los Faros, Albor y Cayo. Se conserva el mapa, la cámara, el movimiento, las reglas de combate y las cantidades/recompensas de los encargos. No se añadieron especies fuera de su hábitat ni se modificó el Documento Maestro.

Las referencias son imágenes aprobadas del creador del ZIP `Emblema_Imagenes_Desde_2026-10-05_Completo.zip`. Las mallas nuevas son **primeras adaptaciones 3D para revisión**, no modelos finales ya aprobados. No se descargaron assets externos.

## Misiones que avanzan con la aventura

- El diario con **Tab** incluye Junco y, una vez completada su cadena, Albor. Presenta las ofertas habilitadas y quién las entrega; oculta los títulos futuros bloqueados. Una misión histórica iniciada sigue visible aunque proceda de una partida anterior con requisitos incompletos.
- Una entrega que habilita otra tanda produce avisos breves de **Nuevo encargo disponible** con título y habitante. No acepta las misiones por el jugador. Continuar una partida no repite esos avisos.
- Los diálogos de entrega informan de las ofertas siguientes en cualquiera de los dos pueblos. Si todavía falta la otra entrega de una tanda, remiten al diario o a los encargos en curso.
- El catálogo editable `encargos/cadenas/catalogo_salbruma.tres` reúne ambas regiones. La detección de ofertas está en Encargos y reutiliza los requisitos existentes; la interfaz no define otra progresión.

Secuencia conservada: dos encargos iniciales de Junco → defensas y cuero → sospechas → rescate → capitán. Las siete entregas permiten Albor. Allí: gruta, arena y caparazones → dudas → testigo → nota y acompañamiento → profeta. Los cierres dorados conservan su comportamiento anterior. Ver `REVISION_MISIONES_SALBRUMA.md` para la tabla completa.

No se reinició la partida personal, no se regalaron entregas ni se adelantó su avance. Al probar, completar y entregar **Pesca bajo asedio** y **Mermar sus filas** habilita la segunda tanda.

## Habitantes incorporados

El creador autorizó repartir provisionalmente los diseños civiles por rol y vestimenta. Se mantienen los nombres y servicios del juego.

| Lámina | Uso en la ruta |
| --- | --- |
| Líder albatros de Puerto Albor | Líder del patio, referencia de oficio específica. Abrigo verde azulado, manto claro y broche. |
| Albatros anciano de túnica rústica | Habitante de Albor y vecino desconfiado/testigo. Chaleco azul y tela rústica. |
| Albatros humanoide de vestido salvia | Pescadora y un habitante de la entrada. Vestido cruzado, faja clara y colgante. |
| Albatros civil de plumaje gris | Guardia de Junco y un habitante de la entrada. Túnica rojiza y cinturón. |
| Albatros humano de chaleco mostaza | Barquero y un habitante de la entrada. Chaleco, camisa clara y pantalón granate. |

Se separaron la pescadora y el instructor del puesto para mejorar la lectura y el acercamiento, sin cambiar la escala del pueblo. Son figuras estáticas que conservan el giro al conversar y las colisiones/interacciones anteriores. El vecino y su cuerpo usan el mismo diseño. El jefe rescatado y su copia acompañante usan el jefe pesquero aprobado ya existente; pescador y taberneras mantienen sus modelos anteriores. No se asignó un diseño civil como identidad definitiva del sicario, profeta o capitán.

Fuentes editables y referencias: `arte_fuente/poblacion_costera/`. Figuras importadas: `personajes/modelos/habitantes/costeros/`. El reparto fijo está en `salbruma.tscn`; las figuras de la investigación son propiedades editables de IntrigaAlbor.

Se corrigió un problema de apoyo previo: el volumen técnico que impide entrar a Albor se consultaba como suelo y situaba vecinos a 7 m de altura cuando el pueblo estaba cerrado. Ahora pertenece a `sin_superficie_de_apoyo` y Suelo lo excluye de sus rayos. La colisión sigue impidiendo entrar al jugador. No se cambiaron las dimensiones del recinto ni las condiciones de admisión.

## Fauna

| Especie | Incorporación |
| --- | --- |
| Uscita | Adaptación de la gacela costera de cuatro vistas: dorado/marfil, cuernos cortos anillados, orejas de membrana azul y aleta caudal. Sustituye el visual de las manadas existentes. |
| Escarión | Cuadrúpedo bajo y robusto, placas ocres superpuestas, cabeza ancha y cola blindada. Conserva los trece individuos y el objeto de cuero del encargo. |
| Krabchio | Caparazón azul grisáceo, seis patas, dos pinzas diferentes y cristales planos asimétricos rosados/azules/marfil. Conserva seis individuos y los caparazones de misión del Cayo. |
| Desgarracarnes | Estudio 3D separado con cuatro patas, pico curvo y manto de plumas. **No aparece en la costa**, no tiene un perfil de combate nuevo ni premios inventados. Espera a sus escenarios posteriores. |

Las tres especies integradas conservan neutralidad/caza voluntaria, encuentros, detección, claves de guardado, experiencia, cantidades y reposición al descansar. La marcha, guardia, gesto propio de ataque, reacción y caída usan el protocolo visual existente y una clase compartida FiguraFauna. Las patas se articulan con IK; paso, altura, adaptación al suelo e intensidad son editables en sus escenas. Esto no cambia el motor ni el alcance físico.

Los materiales importados funcionan también con el recoloreado Anómalo existente, mediante copias independientes. Su rasgo genérico continúa provisional; no se declaran adaptadas las variantes canónicas. Los huesos de las copias de combate son independientes. Para colocar adornos se mide la geometría deformada del esqueleto, evitando dimensiones incorrectas del archivo importado.

Fuentes: `arte_fuente/fauna_costera/`. Escenas y GLB: `fauna/modelos/aprobados/`. Cada `procedencia.json` conserva nombre de lámina y SHA-256 exactos. Los generadores Blender leen las referencias incluidas en el repositorio y mantienen piezas/materiales editables. No se tocaron las fuentes aprobadas anteriores del Portavoz o robusto.

## Verificación

- Herramienta nueva `herramientas/prueba_poblacion_y_ofertas.gd`: **115/115**, ofertas exactas de las dos regiones, no aceptación automática, no repetición al continuar, diario de Albor sin adelantar investigación, habitantes integrados/a escala/apoyados, esqueletos/copias y Anómalos sin mutar materiales compartidos.
- Matriz de desbloqueos: **369/369**, incluye nueva partida, continuación y EXP única.
- Revisión de jugabilidad anterior: **77/77**, conserva admisión a Albor y arsenal aprendido.
- Prueba de fauna con ventana: **71/71**, poblaciones, suelo, neutralidad, E, Guardia, victoria, retirada del animal y retorno, sin fallos.
- Primera tanda de Albor y cadena de investigación por interacciones reales, incluyendo carga y continuidad. La preparación antigua de la prueba de Albor omitía seis entregas del historial guardado: se corrigió el archivo de prueba, sin cambiar el contrato de guardado del juego.
- Movimiento/cámara/agua y encargo del pescador con ocho combates y entrega, con ventana.
- Importación y lanzador sin errores de compilación. Algunas herramientas headless anteriores conservan la advertencia ya conocida de cuatro ObjectDB al cerrar; no es un fallo nuevo de juego.

Capturas y registros de esta tanda: `../PoblacionYFauna/`. Incluye galería de fauna, habitantes, detalle del líder, diario/aviso de Albor, acercamientos en ubicaciones reales y encuentros. Los acercamientos usan un encuadre de revisión de la cámara; no se guardan esos ajustes en el juego.

## Pendientes

Revisión del creador de estas adaptaciones y su acabado; rig/marcha de habitantes; otras láminas civiles todavía no usadas; mercader y herrero con servicios de economía aún abiertos; capitán y demás variantes Klaimyr con sus propios diseños. Para fauna posterior hacen falta sus hábitats construidos y parámetros de combate acordados. Las variantes Anómalas específicas siguen pendientes. No se amplió hacia montañas ni se añadió botín/comercio/crafteo por inferencia.

## Archivos principales de esta tanda

- Misiones/interfaz: `nucleo/encargos.gd`, `nucleo/catalogo_de_cadenas.gd`, `encargos/cadenas/catalogo_salbruma.tres`, `personajes/dador_de_encargos.gd`, `interfaz/interfaz.gd`, `interfaz/menu_de_pausa.gd`.
- Habitantes: `mundo/salbruma/salbruma.tscn` y `intriga_de_albor.gd`, las dos carpetas de fuentes/modelos y `herramientas/blender/construir_poblacion_costera.py`.
- Fauna: escenas Uscita/Escarión/Krabchio, `figura_fauna.gd`, `lagarto_acorazado.gd`, `rasgo_anomalo.gd`, fuentes/modelos y `construir_fauna_costera.py`/`taller_costero.py`.
- Apoyo técnico: `nucleo/suelo.gd`, `mundo/acceso_de_ciudad.gd` y la carga normal de escena en `herramientas/prueba_fauna_salbruma.gd` y la preparación serializable de `herramientas/prueba_albor_encargos.gd`.
- Prueba nueva, documentación de estado y cambios; sus `.uid`/`.import` correspondientes. `project.godot` y el guardado personal no se modifican.

## Continuación: habitantes animados

Las ocho figuras antes estáticas ya tienen copias articuladas y un animador común. El jefe da pasos en sus desplazamientos de misión; el resto conserva sus puestos con reposo/parpadeo. Las fuentes estáticas permanecen intactas. El pendiente de rig/marcha inicial se sustituye por revisión/pulido de esta primera integración. Ver `HABITANTES_ANIMADOS.md` para alcance, pruebas y muestras; los demás pendientes de este informe se mantienen.

## Continuación de oficios · 29/11/2026

Mercader y herrero ya tienen adaptaciones visuales, prefabs y presencia ambiental en Albor/Junco; el pendiente pasa a pulido y servicios de economía. No se agregaron precios o recetas. Ver `OFICIOS_COSTEROS.md`. El Capitán espera asignación del diseño consultado; otros civiles y fauna de escenarios posteriores siguen pendientes.

## Acabado de Uscita y Escarión · 04/12/2026

Revisadas anatomía, marcas, membranas/cuerno/pezuñas del Uscita y placas/collar/cola del Escarión desde sus láminas exactas. Se reemplazan los GLB existentes y sus nativos sin modificar escenas, poblaciones, perfiles, neutralidad o recompensas. Mallas agrupadas por hueso (15/16) y esqueletos de 16/17 huesos con reposo idéntico. Krabchio y Desgarracarnes conservan sus modelos. Prueba funcional actualizada a los siete Krabchio ya existentes y al reconocimiento exclusivo de misión: 73 comprobaciones sin fallos. Informe, galería Blender y pendientes en `REFINADO_FAUNA_Y_PORTAVOZ.md`.
