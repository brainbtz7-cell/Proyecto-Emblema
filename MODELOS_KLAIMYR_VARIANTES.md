# Klaimyr · variantes principal y alternativa

Cuatro primeras adaptaciones 3D editables de la lámina `Bastiones.png` del creador. La Biblia Visual y Razas y Naciones seleccionan el diseño 1 como principal y el 4 como alternativa, en ambos géneros; no se fusionan los diseños ni se incorporan los 2, 3 y 5.

## Ver los modelos

Abrir **Ver_Modelos_Klaimyr.cmd** en esta carpeta. También se puede abrir `herramientas/galeria_variantes_klaimyr.tscn` en Godot y pulsar F6. La galería es independiente de la campaña y no carga ni modifica la partida personal.

- Espacio: iniciar o detener el giro de las cuatro figuras.
- R: restaurar el encuadre y detener el giro.
- Esc: salir.

| Número | Referencia de la lámina | Escena en personajes/modelos/klaimyr/ |
| --- | --- | --- |
| 1 | Principal masculino · Coloso de Arrecife | masculino_principal.tscn |
| 2 | Principal femenino · Guardiana de Coral | femenino_principal.tscn |
| 3 | Alternativo masculino · Defensor del Abismo | masculino_alternativo.tscn |
| 4 | Alternativo femenino · Centinela de las Profundidades | femenino_alternativo.tscn |

## Alcance y decisiones pendientes

Se conserva la dirección mineral y costera: superficies pétreas, placas integradas, rostro plano, cola acuática única, aletas cobrizas y poco dorado. El principal lleva ramificaciones discretas de coral; el alternativo, membranas dorsales. Las proporciones y colores son una interpretación de baja poligonización para la presentación pixelada del juego, pendiente de revisión visual. No constituyen arte final ni incorporan símbolos nuevos, armas o estadísticas por inferencia. El naranja del Portavoz actual se conserva.

**Estos cuatro modelos están preparados en escenas de arte; todavía no están asignados a los asaltantes, al capitán ni a los civiles de Salbruma.** La pregunta de prioridad entre variantes y personajes de campaña queda abierta con el creador. No se eligió por inferencia qué diseño debe representar cada papel.

El concepto y el GLB de capitán que ya traía el repositorio se inspeccionaron: tienen esqueleto, pero no clips de animación, y siguen siendo una propuesta del colega sin confirmación de aprobación. Se conservaron intactos; no se presentan como un diseño canónico aprobado.

## Edición y reutilización

Cada PackedScene contiene las piezas y materiales editables. Instanciarla como un modelo visual, conservando el cuerpo físico y los sistemas del personaje que vaya a utilizarla. No contiene colisiones ni lógica de misiones o recompensas.

Se reutiliza `jugador/figura_klaimyr.gd`: respiración, parpadeo, deslizamiento de la cola y gestos heredados de ataque/guardia. Mantiene los nodos de torso, cabeza y brazos del Portavoz para futuras vinculaciones. Esto no equivale a un rig esquelético completo ni asigna automáticamente un arma o el controlador moderno de ataques del Guerrero.

Las orejas/aletas cefálicas y las placas nuevas tienen frente, dorso y cantos cerrados. El material de cola tiene fase independiente por instancia para que una figura no anime las demás.

El generador `herramientas/construir_variantes_klaimyr.gd` reutiliza los auxiliares del Portavoz. Sus dimensiones y paletas están separadas por variante. Ejecutarlo vuelve a escribir las cuatro escenas: guardar antes las modificaciones manuales que se quieran conservar. La lámina original está archivada en `arte_fuente/referencias_aprobadas/klaimyr_bastiones_1_a_5.png`.

## Verificación

`herramientas/revisar_variantes_klaimyr.gd` comprueba las cuatro escenas, geometría finita, ausencia de piernas y colisiones nuevas, cierre de aletas/placas, independencia de material caudal, reposo, gestos y rotación de la galería: 42 comprobaciones sin fallos. Capturas frontales, traseras e individuales en `../CapturasVariantesKlaimyr/`.

Las regresiones de importación, movimiento, encargo y Portavoz se registran junto al proyecto con el prefijo `klaimyr_final_`. No se modifican escenas de campaña, combate, guardado ni project.godot. Sin assets externos ni publicación remota.
