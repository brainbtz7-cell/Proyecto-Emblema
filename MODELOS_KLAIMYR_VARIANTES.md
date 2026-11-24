# Klaimyr · pruebas descartadas

**Estado vigente:** las dos tandas fueron rechazadas por el creador. Además aclaró que las imágenes usadas no son sus diseños correctos para esta adaptación. No reutilizar Bastiones.png ni el concepto del capitán como referencia de este trabajo. Después el creador aportó el ZIP correcto y eligió el bandido robusto 12. El trabajo vigente está en BANDIDO_ROBUSTO_ESTUDIO.md; estas pruebas siguen descartadas y no se asignaron a personajes de campaña.

Antecedente: segunda revisión de cuatro adaptaciones 3D editables de la lámina `Bastiones.png` del creador. La Biblia Visual y Razas y Naciones seleccionan el diseño 1 como principal y el 4 como alternativa, en ambos géneros; no se fusionan los diseños ni se incorporan los 2, 3 y 5.

## Ver los modelos

Para consultar este antecedente descartado, abrir `herramientas/galeria_variantes_klaimyr.tscn` en Godot y pulsar F6. **Ver_Modelos_Klaimyr.cmd ahora abre el estudio vigente del bandido robusto 12.** La galería es independiente de la campaña y no carga ni modifica la partida personal.

- 1–4: aislar una figura; 0: volver a las cuatro.
- V: alternar tres cuartos, frente, perfil y espalda.
- S: ver solo las siluetas.
- P: comparar vista de modelado sin pixelado y definición de juego.
- Espacio: iniciar o detener el giro de las figuras.
- R: restaurar el encuadre y detener el giro.
- Esc: salir.

| Número | Referencia de la lámina | Escena en personajes/modelos/klaimyr/ |
| --- | --- | --- |
| 1 | Principal masculino · Coloso de Arrecife | masculino_principal.tscn |
| 2 | Principal femenino · Guardiana de Coral | femenino_principal.tscn |
| 3 | Alternativo masculino · Defensor del Abismo | masculino_alternativo.tscn |
| 4 | Alternativo femenino · Centinela de las Profundidades | femenino_alternativo.tscn |

## Alcance y decisiones pendientes

La primera versión fue rechazada por el creador: demasiado parecidas entre sí, alejadas de la referencia y con una lectura de piernas además de cola. Las comprobaciones de nombres de nodos no demostraban una anatomía correcta. Esa entrega queda como antecedente en Git y en ../CapturasVariantesKlaimyr; no se considera aprobada.

La revisión 2 reconstruye el cuerpo de Bastión con proporciones más alargadas, cabeza menor, rostro plano sin hocico de caja, torso y brazos continuos, placas curvadas de bajo relieve y cráneo con láminas barridas hacia atrás. La unión inferior baja por una sola piel caudal, sin volúmenes pares de cadera ni apoyos que sugieran piernas. El principal masculino usa placas dorsales superpuestas; el principal femenino, coral ramificado. Los alternativos usan membranas dorsales y de antebrazo, con mayor altura y menor ancho en la variante femenina. Se conservan las paletas minerales y cobrizas de las referencias; no se cambió el Portavoz naranja.

Es una adaptación estilizada de baja poligonización pendiente de revisión del creador, no una reproducción final ni una aprobación nueva del diseño. No se introducen símbolos, armas o estadísticas.

**Estos cuatro modelos están preparados en escenas de arte; todavía no están asignados a los asaltantes, al capitán ni a los civiles de Salbruma.** La asignación a personajes de campaña sigue pendiente de definir con el creador. No se eligió por inferencia qué diseño debe representar cada papel.

El concepto y el GLB de capitán que ya traía el repositorio se inspeccionaron: tienen esqueleto, pero no clips de animación, y siguen siendo una propuesta del colega sin confirmación de aprobación. Se conservaron intactos; no se presentan como un diseño canónico aprobado.

## Edición y reutilización

Cada PackedScene contiene las piezas y materiales editables. Instanciarla como un modelo visual, conservando el cuerpo físico y los sistemas del personaje que vaya a utilizarla. No contiene colisiones ni lógica de misiones o recompensas.

Se reutiliza el contrato y `jugador/figura_klaimyr.gd`: respiración, parpadeo, deslizamiento de la cola y gestos heredados de ataque/guardia. Mantiene los nodos de torso, cabeza y brazos del Portavoz para futuras vinculaciones. Esto no equivale a un rig esquelético completo ni asigna automáticamente un arma o el controlador moderno de ataques del Guerrero.

Las orejas/aletas cefálicas y las placas nuevas tienen frente, dorso y cantos cerrados. El material de cola tiene fase independiente por instancia para que una figura no anime las demás.

El generador `herramientas/construir_variantes_klaimyr.gd` ahora construye geometría propia de Bastión; comparte auxiliares de malla/material con el Portavoz, sin alterar su fuente. Las proporciones y paletas se editan en los cuatro recursos `personajes/modelos/klaimyr/perfiles/*.tres`, con campos documentados y editables en el Inspector. Son dimensiones de modelado provisionales, no alturas canónicas ni valores físicos de campaña.

Después de cambiar un perfil, ejecutar el generador con Godot (`--headless --path . -s herramientas/construir_variantes_klaimyr.gd`) vuelve a escribir las cuatro escenas: guardar antes las modificaciones manuales que se quieran conservar. La lámina original sigue en `arte_fuente/referencias_aprobadas/klaimyr_bastiones_1_a_5.png`.

## Verificación

`herramientas/revisar_variantes_klaimyr.gd` comprueba las cuatro escenas, geometría finita, ausencia de colisiones nuevas, cierre y orientación de aletas/placas, independencia de material caudal, reposo, gestos y rotación. La piel de la cola se comprueba como volumen cerrado y componente conectado, y la base inferior contiene solamente esa malla. Son 54 comprobaciones sin fallos; se complementan con revisión visual frontal, lateral, trasera y en silueta, no solo con nombres de nodos.

Capturas de la revisión 2 en `../CapturasKlaimyrRevision2/`: 01 conjunto; 02 espalda; 03 individuales; 04 frente; 04b pixelado de juego; 05 siluetas frontales; 06 perfiles y 07 siluetas laterales. También se inspeccionó el Portavoz existente de frente, perfil y espalda (08); no se modificó su modelo.

Las regresiones de importación, movimiento y encargo se registran junto al proyecto con el prefijo `klaimyr_r2_`. No se modifican escenas de campaña, combate, guardado ni project.godot. Sin assets externos ni publicación remota.
