# Selector de subclase: panel estable desde la primera elección

Corrección sobre `d516170`, únicamente en la copia aislada. El creador aclaró que se desplazaba todo el panel, incluida la descripción.

## Reproducción

Al seleccionar la primera subclase se recalculaba la altura reservada al panel a partir del mínimo de un contenido que todavía estaba cambiando de ancho y acomodando sus líneas. Como el menú conserva el borde inferior, aumentar esa altura lo desplazaba hacia arriba. También aparecía una variación lateral de dos unidades al activarse la barra de desplazamiento.

La prueba nueva reprodujo el fallo antes de modificar el menú: **85 controles, 2 fallos** de posición/tamaño en la primera elección de Guerrero, en 1280×720 y 1920×1080. Una medición en 1280×720 pasó de Y=236 y altura=430 a Y=54 y altura=612. Las aperturas posteriores ya usaban medidas acomodadas.

## Cambio

`interfaz/menu_principal.gd` reserva una altura estable mediante `altura_selector` (430 unidades, editable), limitada al espacio real de la ventana. La descripción puede ocupar más líneas dentro del área desplazable; no agranda ni reposiciona el panel exterior.

El espacio de la barra vertical se reserva desde el inicio y se descuenta del ancho de contenido. La barra solo se muestra cuando hace falta y no produce otro cambio de ancho. Se conserva el foco automático para alcanzar Continuar mediante teclado en pantallas pequeñas. No se altera la disposición por tercios, las clases, las habilidades, los textos o el guardado.

Referencia técnica: [ScrollContainer, SCROLL_MODE_RESERVE](https://docs.godotengine.org/en/stable/classes/class_scrollcontainer.html#enum-scrollcontainer-scrollmode). No se introducen esperas para abrir la subclase ni se exige seleccionar dos veces.

## Verificación

**183 controles sin ventanas aprobados:**

- 85 del selector: las cuatro clases y sus dos subclases en 1280×720, 1920×1080, 960×540 y 640×480. Apertura, primera elección, cambio a la otra opción, reapertura, ficha, límites de pantalla y desplazamiento por teclado. Se observan varios cuadros después de cada interacción para detectar saltos transitorios.
- 98 de composición/menú: reparto por tercios, alineación de encabezados, niebla, logo, selección progresiva, nombre, fundidos, Continuar y recuperación ante fallo de carga.

Se usan PopupMenu y medidas de los controles reales, con perfil temporal y destino mínimo. No se abrió juego, editor, debugger ni una ventana de revisión gráfica, y no se cargó la aventura. Los registros finales no contienen errores ni avisos del motor. [Evidencia antes/después](arte_fuente/selector_panel_estable/despues.log) y [medidas](arte_fuente/selector_panel_estable/medidas_despues.json).

Comprobador permanente: `herramientas/prueba_estabilidad_selector.gd`. El registro `antes.log` conserva los dos fallos esperados de la reproducción; no es una prueba pendiente de la corrección.

## Probar

Cerrar la ejecución anterior y abrir `C:\Users\Emi\Desktop\Emblema\Probar_Kharzun_Aislado.cmd`. Nueva partida → elegir clase → abrir Subclase → elegir una opción por primera vez. El panel y la descripción deben conservar su posición. No hace falta borrar la partida.

La versión habitual `a0edef3` permanece intacta. Sin cambios a Windows/Overwolf, escenas de Kharzun, créditos, integración al juego principal o publicación remota.
