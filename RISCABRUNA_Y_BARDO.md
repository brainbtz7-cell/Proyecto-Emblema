# Riscabruna, Gruta y canciones del Bardo

**Estado vigente · 09/12/2026:** ciudad nueva integrada en dos distritos con los siete encargos existentes y sus recompensas. Guía de ubicaciones y guardado: [CIUDAD_RISCABRUNA.md](CIUDAD_RISCABRUNA.md). Las descripciones de cuatro sectores de abajo son antecedentes; sus rutas de nodos persisten para conservar identidades, pero ya no construyen la ciudad anterior. El guion de catorce encargos y el cierre entre mitades por M7 siguen pendientes.

**Diseño solicitado el 09/12:** el creador conserva el acabado gráfico actual y pide dos mitades urbanas con catorce encargos. PROPUESTA_RISCABRUNA_DOS_DISTRITOS.md, revisión 0.2, desarrolla distribución y catorce misiones con un compañero protagonista inspirado en Nehemías; La Voz impulsa al Portavoz a alentarlo y respaldarlo. Escenas y reclutamiento concretos propuestos para revisión. La narrativa ampliada no está implementada; la arquitectura de dos distritos ya está integrada y conserva las siete identidades actuales.

Actualización 05/12: se incorporan dos apariciones ambientales anteriores, junto al pescador en Junco y tocando sentado en una arboleda provisional del camino a Albor. Se conserva este encuentro de Praderas como reclutamiento, sin requisitos de haber visto las apariciones, con la misma compañía y canciones. Guardado compatible y una sola identidad; detalles, música y pruebas vigentes en ENCUENTROS_PREVIOS_BARDO.md. La prueba histórica prepara las entregas lejos del portal de la Gruta para no iniciar un viaje durante su preparación; 100/100 sin fallos tras ese ajuste.

Actualización posterior del 03/12: la conservación de las dos visitas al Bastión citada abajo fue reemplazada por decisión del creador en BASTION_SIGILO.md. Riscabruna, Gruta y Bardo se conservan; el nuevo rescate usa una incursión compacta.

03/12/2026. Continúa el mapa costero aceptado por el creador. Fuentes: Maestro v66, Misiones y Escenarios edición 3, Guía de Escenarios y siete láminas caprinas locales aprobadas. Las láminas están aprobadas; estas adaptaciones 3D y la arquitectura quedan para revisión visual.

## Decisiones e implementación

- La Gruta conserva su visita desde Faros para el encargo de Albor. Su fondo conecta con Riscabruna **después de entregar los siete encargos de Albor**, con retorno al interior. Decisión expresa del creador; reemplaza la cámara sin salida y amplía la conexión descrita en la guía, sin dependencia circular.
- Bardo: **+1 Iniciativa o +1 a la tirada de Ataque**, nombres descriptivos y cifras provisionales editables. Una sola canción equipada fuera del combate. No modifica clase, equipo, daño, Agilidad o casillas activas del Guerrero.
- Costa, dimensiones, siete Krabchio, cofres, progresión de ambos pueblos y dos visitas al Bastión conservados. Riscabruna se conecta al extremo existente del Paso sin reubicarlos.

## Ciudad y habitantes

Cuatro sectores aislados a 360 metros técnicos entre sí, por encima del alcance de la niebla; no son distancias cartográficas. Mismo jugador/cámara y sistema existente de fundidos. Roca visible, calzada firme y entradas separadas de los disparadores. Rótulos antes del límite solo al cambiar de SubZona, nunca entre sectores internos.

| Sector | Contenido |
| --- | --- |
| Puerta de carga | Almacenes, carga de lana/madera, minero, retorno al Paso y boca del pasaje de la Gruta. |
| Plaza de talleres | Taberna transitable con tabernera caprina, herrería propia con herrero/yunque y mercader. |
| Barrio de canteros | Viviendas, bloques de cantería, jefe y aldeana de capa azul. |
| Camino minero | Acopios, anclajes provisionales, artesano y cierre visible hacia las futuras Canteras. |

Siete modelos articulados originales: jefe, tabernera, herrero, minero, mercader, artesano y aldeana. Cuernos macizos estriados, orejas cerradas, hocicos cortos, pupila horizontal, barba/cabello, manos y pezuñas hendidas. Vestimenta/herramientas según su lámina. Comparten respiración, mirada, parpadeo y contrato de animación de los habitantes existentes; no sustituyen al protagonista ni a los aviarios costeros.

La taberna reutiliza el descanso gratuito y cancelable del prototipo: cura y repone fauna común, sin reponer enemigos únicos de misión. Piedra/madera y cubierta gris son propuestas iniciales; conserva el cartel compartido y recorta el techo al entrar. Mercader y herrero conversan, sin ofrecer comercio/recetas aún no definidos para Riscabruna. No se inventan precios, recompensas o siete encargos sin sus objetivos físicos.

## Cómo probar

1. Continuar. Tras entregar los siete encargos de Albor, salir al norte hacia Praderas y hablar con E al Bardo. Se puede posponer su compañía.
2. Al aceptarlo, elegir Canción de Iniciativa o Canción de Ataque. Iniciativa es la selección inicial compatible con acompañantes ya reclutados. E permite cambiarla o seguir camino, fuera de combate.
3. Seguir al oeste por el Paso hasta RISCABRUNA y cruzar el límite. Alternativamente, volver a la Gruta y cruzar su fondo cuando se habilite.
4. La calzada une los cuatro sectores mediante fundidos bidireccionales. En la plaza, entrar en la taberna y hablar con su tabernera para descansar. La herrería tiene entrada física y techo recortable.
5. M presenta el sector, vecinos, descanso y pasaje; la brújula usa suelo/calzada locales. La Puerta de carga vuelve al Paso o al interior de la Gruta.

La llegada constata el objetivo ya existente de llegar a la ciudad minera: queda cumplido, **sin entregar automáticamente la misión dorada**, crear otra visión o dar por resuelto el arco de la cumbre. Su continuación depende del bloque minero pendiente.

## Canciones y guardado

`nucleo/canciones_bardo_prueba.tres`: nombres y cifras. El Bardo guarda compañía, posición y canción en su identidad existente. Partidas previas sin canción reciben Iniciativa; datos inválidos se reemplazan por una opción válida. Nunca se suman ambos beneficios ni se apilan copias.

Cada duelo copia el beneficio al iniciar. Ataque y porcentaje de acierto usan la misma suma; v2 conserva sus dados naturales y daño. Iniciativa se añade al orden vigente: comparación de Agilidad en v2 y tirada en los encuentros anteriores. La canción aparece bajo turno/postura y en la ficha; también se muestra en los combates anteriores. No se declara migrados al sicario/profeta.

El acompañante se reúne durante el negro, antes de volver la imagen. Su rayo cercano a los pies evita tomar la cubierta de la Gruta por piso. No colisiona contra protagonista/cámara ni se convierte en una unidad de combate con acciones propias.

## Archivos y edición

- `mundo/riscabruna/`: ciudad, cuatro escenas independientes, relieve y composición. NPC colocados en las escenas para recolocarlos manualmente.
- `personajes/modelos/caprinos/`: siete GLB y escenas animadas. `arte_fuente/caprinos/`: siete Blender editables, referencias empaquetadas y registro SHA-256.
- `herramientas/blender/construir_caprinos.py` y `renderizar_caprinos.py`: generación original y vistas CPU sin descargas/ventanas. `../RiscabrunaYBardo/Caprinos_Revision.png` muestra modelos reales en Blender, **no capturas del juego**.
- `personajes/encuentro_bardo.gd`, `nucleo/canciones_del_bardo.gd` y recurso de prueba: selección, persistencia y beneficio compartido.
- `mundo/bote_de_viaje.gd`: condición opcional por cadena, sonido configurable y reunión de acompañantes; conserva los viajes anteriores.
- Presentadores/motor de combate, mapa/plano local/brújula y ancla regional: beneficio y nueva localidad.
- Escena grande `mundo/salbruma/salbruma.tscn`: solo nuevo recurso/instancia de Riscabruna. Sin modificar `project.godot`, Documento Maestro, partida personal o remoto.

## Pendientes vigentes

1. Siete encargos mineros: derrumbes, cinco garras, siete minerales de Krabchio, tres obreros, remanente/Pacificador, nidal y responsabilidad de la ciudad. Todavía no se ofrecen sin sus objetivos accesibles.
2. Tres etapas completas de Praderas y escenario final del Paso; Escariones/Desgarracarnes y revisión de sus modelos/fichas. La conexión y el Bardo ya se pueden recorrer.
3. Canteras 3, Galerías 4, Nidal, Cumbre, Serrabeak/resolución no letal y Estribos del Risco. No se simula haber completado la región.
4. Economía/forja de Riscabruna, recompensas, diálogos y nombres propios definitivos; progresión de canciones y otros diseños civiles caprinos.
5. Revisión visual de los siete modelos, vestimenta/pesos finos y arquitectura; sicario/profeta aún en motor anterior.

## Verificación

`herramientas/prueba_riscabruna_bardo.gd`: visita temprana de Gruta, bloqueo por entregas, modelos articulados, aislamiento, rótulos antes del límite, cruces físicos y retornos, reunión del Bardo, taberna, canciones en ambos motores/ayudas y continuidad de partida dentro de ciudad. Registros/vistas CPU en `../RiscabrunaYBardo`. Ejecuciones sin ventanas ni uso del guardado personal.

Cierre: **100/100 nuevas y 824/824 de regresión** (motor 36, kit 36, pasivas 40, profeta/Bardo 23, desbloqueos 400, rediseño 76, Bastión 69, reconocimiento 57, vida/equipo/natación 43 y cofre 44). Calzada completa de los cuatro sectores probada a pie, sin salto o nado. Movimiento/cámara/agua y encargo Uscita adicionales con salida 0, `ENCARGO_V2_FINAL: true`. Importación Godot sin ERROR/WARNING. Solo `captura_prueba` conserva el aviso heredado de cuatro ObjectDB al cerrar (QA-03); registros finales nuevos sin errores/avisos. Renders de los siete modelos inspeccionados en CPU, sin declarar una revisión gráfica nueva del juego.
