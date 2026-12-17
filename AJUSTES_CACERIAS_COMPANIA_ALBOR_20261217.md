# Cacerías, compañeros y terreno de Albor · 17/12/2026

La revisión se prepara en `C:/Users/Emi/.codex/worktrees/ajustes-companeros/EmblemaGodot-Revision`, separada de la carpeta del acceso directo. Solo se traslada la entrega completa después de pasar las comprobaciones. La versión estable anterior es `7058c27`.

## Arranque protegido

Un cambio incompleto al tablón produjo un error de inferencia de tipos e impidió crear la interfaz. Se corrigió y se devolvió primero la carpeta jugable al commit estable. Los ajustes posteriores se completaron en la copia aislada.

`herramientas/verificar_revision.ps1` inicia Godot sin ventanas con otro perfil, revisa el registro y rechaza errores del motor, errores de scripts, controles fallidos y pruebas sin marcador final. Se probó con un error deliberado y salida cero de Godot: lo rechazó. El aviso conocido del almacén de certificados raíz de Windows es la única excepción específica.

El lanzador `Jugar_Proyecto_Emblema.cmd` conserva el acceso habitual y añade una comprobación breve del menú. Ya no inicia una importación global en cada apertura. Su perfil de comprobación no utiliza la partida habitual. Durante la incorporación de una revisión completa, un archivo temporal de bloqueo evita iniciar a mitad de la actualización. Las reglas quedan en `AGENTS.md`; el comprobador no publica archivos por sí mismo.

## Encargos y Domador

- El tablón de Junco publica las cacerías del Maestro habilitadas para el Domador. Indica al solicitante y su ubicación. El Maestro conserva la conversación y la asignación: leer el anuncio no concede la habilidad ni activa gratis la cacería.
- Cacerías aceptadas y completadas mantienen su estado propio y se muestran en los dos grupos correspondientes del tablón. No alteran las siete entregas regionales ni otorgan EXP extra.
- Rastreo sigue siendo certero y reducido; ahora también provoca Acoso después de aprender el Vínculo con la cacería del Uscita. Todo se resuelve dentro de una principal, sin segunda tirada ni ataque a un rival ya derrotado.
- Rastreado dura tres turnos propios. El básico combinado renueva los tres. Rastreo permanece bloqueado mientras la marca está activa. `KitDomador.duracion_rastreo` y los factores de daño siguen editables.

## Seguimiento y Escarión

El Whiskerwolf elimina huellas residuales al alcanzar al jugador, usa margen de reanudación, limita la aproximación a cada huella y deja de perseguir puntos inaccesibles cercanos. Caminar y nado conservan sus clips y ajustes de apoyo. No se regeneró el modelo.

Los tres Escariones usan referencias correspondientes a sus pasos cortos: marcha aproximada de 0,223 m/s por ciclo normal y carrera de 0,756 m/s, en vez de las referencias genéricas 1,5/4 m/s. El motor adapta la reproducción a la velocidad física real, con cambio a carrera desde 1,4 m/s y límite de ritmo 7. La escala del ejemplar especial sigue compensada por el actor. No se acelera el desplazamiento físico ni se cambian sus atributos. `herramientas/medir_cadencia_escariones.gd` permite contrastar los apoyos del clip; la verificación mide la parte central de la fase de apoyo, evitando confundir la recuperación de una pata con su contacto con el suelo.

## Nehemías

El Maestro de obras recibe el nombre propuesto **Nehemías**, conservando su identidad, oficio, encargos y decisiones guardadas. Comparte el controlador de seguimiento con el Bardo; no obtiene un kit de combate.

| Encargo | Presencia física |
|---|---|
| Anúnciate ante el mandamás | Acompaña las inspecciones en los tres tramos de Canteras. |
| Lo que falta en los almacenes | Revisa junto al jugador los registros y necesidades de los oficios. |
| Volver a unir la ciudad | Acompaña la revisión de los apoyos y la maniobra. |
| Ecos bajo la roca | Acompaña el acceso y rescate en Boca de Mina/Galerías. |
| De vuelta a casa | Acompaña la recepción de los rescatados y sus registros. |
| Los olvidados de la veta | Está presente en la Cámara del remanente y la Veta herida. |
| Lo que cuesta la piedra | Acompaña la búsqueda de documentos; conserva su decisión de respaldo. |

Durante los recados, cacerías, recolección y conversaciones independientes permanece trabajando. Las condiciones se derivan del encargo activo y del sector actual; no hacen falta nuevas banderas de guardado. `misiones_con_compania` permite revisar la selección. La invitación final y la pérdida del vínculo por agredir al remanente se conservan.

## Bardo visible

Después del reclutamiento, el mismo actor sigue al protagonista en Junco, Albor, ambos distritos de Riscabruna y Praderas de Piedra, donde tiene lugar su encuentro definitivo. En el resto de la exploración mantiene sus bonos y retrato, sin figura física. No se añaden copias del Bardo.

Las apariciones previas al reclutamiento mantienen su orden y música. Las canciones se siguen cambiando desde Tab; no se vuelve a asignar E al cambio de canción. El laúd se transporta a la espalda durante la marcha normal. Los seguidores no bloquean al protagonista, se detienen durante diálogos y quedan fuera de la arena de combate.

## Terreno de Albor

`mundo/albor/perfil_del_suelo.gd` crea una terraza local firme para los solares y las calles, con transición de cuatro metros hacia el relieve y la costa. No modifica el terreno continental ni la distribución horizontal de la ciudad.

La copia física, el acabado arenoso, la preview, las estructuras trasladadas, las pasarelas, el cobertizo y el pavimento cívico toman la misma referencia de altura. El agua utiliza el relieve local. Se conserva el río, el muelle, los interiores y el ramal custodiado hacia Praderas.

`mundo/preparados/albor.res` contiene la malla y colisión actualizadas: no se reconstruye la geografía completa cada vez que se abre el mundo. La firma incluye el perfil del suelo. Al continuar dentro de Albor, una posición que quede bajo el nuevo suelo se apoya de nuevo sin reiniciar la campaña.

## Comprobación y límites

**168 controles aprobados, sin fallos**, más arranque del menú y rechazo del error controlado. Registros en `arte_fuente/ajustes_costa_compania_20261217/`. Se comprueban motor de combate, órdenes, anuncios y estados, condiciones de compañía, reposo estable, cadencia de patas, terreno preparado, solares, accesos, rampas, muelle, huida y compatibilidad del guardado. El filtro de arranque se verifica también con un error controlado.

Las pruebas son sin ventanas y con perfil independiente. No se abrió el debugger, no se midieron FPS nuevos ni se capturó una revisión artística del terreno. La valoración visual de la adaptación final queda para la prueba del creador. No se generaron assets ni se gastaron créditos Meshy.

Para probar la entrega incorporada, usar el acceso habitual y **Continuar**. No hace falta Nueva partida. Commit local; sin subida a GitHub.
