# Árboles y pueblos de Salbruma · refinado visual

24/11/2026. Pedido del creador: refinar los árboles y los pueblos disponibles. Aplicado al modelo de árbol compartido, las catorce casas actuales y los dos puestos de Junco/Albor. Sin nuevas construcciones, distribución, servicios, interacciones ni assets externos.

Actualización posterior del mismo día: dos casas se convirtieron en tabernas transitables por pedido explícito del creador. Ese cambio funcional y sus nuevas colisiones/interiores están descritos en **TABERNAS_Y_SERVICIOS.md**; las cifras de huella física de este informe corresponden al refinado anterior.

## Dirección y cambios

Se consultó la Guía de Escenarios e Interacciones Ambientales recibida y la Biblia Visual. La guía define pueblos civiles y costeros: Junco pesquero y sencillo, Albor algo más comercial, con madera reparada, piedra local, lona, soga y paleta apagada. La arquitectura definitiva sigue pendiente. Esta pasada es una propuesta editable sobre los edificios existentes; no fija especies de árbol, emblemas, templos ni arquitectura canónica nueva.

- Árboles con tronco curvo y afinado, cinco raíces de apoyo visual, bifurcaciones y ramas de diferentes alturas. Tres siluetas estables por posición: abierta, inclinada y compacta. Copas de lóbulos irregulares con más hueco bajo la copa y una paleta verde costera. Conservan viento, tintes de la arboleda y ventana de follaje de la cámara.
- Casas con hastiales de revoque, entramados, respiradero, aleros apoyados, cumbrera, puerta de tablones y herrajes, marcos y contraventanas. Tejas curvas con relieve geométrico. La cubierta base conserva la sombra general; el relieve fino no proyecta sombra propia para evitar moteado de autosombreado.
- Junco incorpora tablones bajos y refuerzos de madera sencillos. Albor utiliza pequeños remates de piedra y jambas más regulares, dentro de las mismas casas y colores existentes.
- Puestos de los dos pueblos con lona a franjas suaves, faldón, refuerzos, tablones de mostrador, rollos de tela y cuerdas. Son decoración; no habilitan comercio ni anuncian mercancías disponibles. El puesto del campamento conserva su modelo anterior.

No se modifican los habitantes recién incorporados, la cámara, el terreno, el agua, las dimensiones del mapa, los accesos, las defensas de misión ni las mecánicas.

## Archivos y edición

| Archivo | Uso |
| --- | --- |
| `mundo/arbol.tscn` | Mantiene la entrada y la colisión histórica del árbol. |
| `mundo/vegetacion/arbol_costero.gd` | Genera y comparte las mallas de las tres siluetas. |
| `mundo/casa_costera.gd` | Geometría visual de fachadas, tejados y puestos. |
| `mundo/mallas_de_entorno.gd` | Agrupa piezas por material para reducir nodos de dibujo. |
| `mundo/salbruma/elementos_de_salbruma.gd` | Integra el refinado en las posiciones y plantas existentes. |
| `herramientas/captura_refinado_entorno.gd` | Capturas con cámaras fijas, huella física, reparto y medición orientativa de GPU. |
| `herramientas/prueba_mallas_entorno.gd` | Normales exteriores, superficies válidas, colisión, shader de follaje y reconstrucción de variantes. |

En el Inspector de un árbol colocado a mano, **silueta** permite elegir −1 automática, 0 abierta, 1 inclinada y 2 compacta. Cambiarla reconstruye el visual sin duplicarlo y conserva el tinte. La arboleda mantiene sus reglas, semilla, posiciones, giros y escalas.

En **Elementos**, `refinar_construcciones` permite comparar con los edificios anteriores y `detalle_tejas` apaga solo el relieve geométrico del tejado. **Reconstruir visuales** aplica los cambios en el editor. La colocación de las construcciones sigue siendo procedural, como antes: `_puerto()` y `_puerto_albor()` guardan sus plantas, alturas, posiciones y giros. Los hijos generados se reconstruyen; no son nuevas escenas de interiores.

Se agrupan detalles por material: cada árbol utiliza dos mallas compartidas frente a las nueve piezas visibles del anterior. Las tejas y tablones no añaden un nodo por pieza. Las casas conservan materiales comunes y una malla adicional para el relieve del tejado. Más geometría no implica una promesa de rendimiento en todos los equipos.

Las escenas grandes `salbruma.tscn`, `terreno_de_prueba.tscn` y `project.godot` no cambian. El archivo de guardado personal tampoco se modifica.

## Verificación

- Comparación antes/después: **296 formas físicas idénticas**, incluyendo transformaciones, tamaños y capas del árbol; **205 árboles** con la misma posición, giro y escala. Se conservan las huellas de edificios y mostradores.
- **19 comprobaciones de geometría** sin fallos: normales hacia afuera, tejas orientadas correctamente, vértices/normales finitos, cilindro histórico y cambio de variante sin duplicados. Se corrigieron superficies invertidas durante la revisión.
- **77 comprobaciones integradas de jugabilidad** sin fallos, incluidos encargos, armas, acceso a Albor y retorno de combate. Prueba de fondos de combate correcta: copia visual sin cuerpos nuevos ni cambios en exploración.
- Movimiento, cámara, escalones, agua y encargo de siete Uscita con entrega completos en GPU. Importación sin ERROR/WARNING y lanzador habitual con `/comprobar` correcto.
- Diez cámaras comparables y una lámina de variantes; inspección visual de fachadas, tejados, árboles y ambos pueblos. Algunas herramientas headless conservan la advertencia heredada de cuatro ObjectDB al cerrar; la importación y esta captura final no muestran errores.

Capturas y registros locales en `../RefinadoEntorno/`: `Antes`, `Despues`, `Regresion`, `comparacion_entorno.jpg` y `refinado_entorno.jpg`. Cada comparación incluye `huella_fisica.json` y `render.json`.

Las medianas locales de 20 muestras del viewport principal, a 640 × 360 internos sobre Radeon RX 580, quedaron entre unos **2,2 y 3,8 ms** en las diez vistas finales. Son muestras orientativas con otras cargas presentes, no FPS totales ni una comparación estadística de rendimiento. No se cambia la resolución para obtener esas cifras.

## Probar

Cerrar una instancia anterior y abrir `Jugar_Proyecto_Emblema.cmd`. **Continuar** carga los visuales nuevos sin reiniciar el progreso. Junco se revisa desde sus calles y muelle; Albor mantiene el requisito de las siete entregas. La comparación visual prepara ese progreso solamente en memoria y no altera la partida personal.
