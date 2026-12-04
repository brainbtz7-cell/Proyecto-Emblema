# Acceso único de Junco: rocas bajas y bloqueo de salto

04/12/2026 · Godot 4.7.2 / Forward+.

## Decisión vigente

El creador pidió impedir el acceso por fuera de la línea punteada, prefirió piedras y después autorizó expresamente un muro invisible para impedir saltarlas, pidiendo rocas más pequeñas y separadas de los árboles. Esta autorización sustituye el intento inicial de resolver todo con rocas altas; esa variante no se conserva como resultado.

## Implementación

- La vista exterior de Junco tiene un contorno irregular de **rocas bajas**, con un único paso abierto de unos cinco metros frente a la línea punteada. Se cierran frente, laterales y ribera; no se extiende el punteado alrededor del pueblo.
- Se reutiliza Roca.glb de la biblioteca original. Las piedras visibles quedan entre .75 y 1.20 m sobre el nivel superior de tierra/agua de su huella. Tamaño, giro y posición varían de forma controlada.
- No se planta una roca si su huella invade un margen de **dos metros respecto del centro de un tronco existente**. No se mueven o eliminan árboles. Donde hay un árbol, queda libre su espacio; el cierre técnico sigue funcionando.
- Un bloqueo técnico continuo de salto sigue ese contorno, incluido el lado del río. Tiene altura ajustable de cinco metros sobre el suelo/agua y se prolonga hacia el lecho para evitar pasar nadando por debajo. Usa una capa que el personaje detecta y la cámara exterior ignora; no se usa como superficie de apoyo para vecinos o consultas de suelo. La roca visible conserva su propia colisión derivada del modelo.
- Se retira el acceso automático que enviaba a Junco al pisar cualquier lugar de su vista exterior. Solo el paso señalado activa el fundido y la aparición anteriores. Un guardado antiguo que haya quedado sobre el nuevo cierre o dentro de la vista exterior se apoya junto a la entrada al cargar, sin cambiar PV, experiencia, inventario o encargos; no se restaura esa corrección continuamente durante el juego.
- El inicio del desvío a Marismas pasa de (54,34) a (44,34), antes del cierre, para que la continuación hacia Albor siga accesible desde el camino. El resto del trazado y sus destinos se conserva.

No se cambia el pueblo jugable, sus dimensiones, interiores, barcas, servicios, misiones o combate. No se agregan assets externos, paquetes o arte final. No se cambia project.godot, salbruma.tscn, Documento Maestro o remoto. La composición, densidad, altura visible, margen con árboles y bloqueo técnico siguen siendo controles revisables.

## Edición y archivos

- mundo/junco/cierre_rocoso_del_acceso.gd: contorno, filtro de árboles, rocas, colisión visible y bloqueo de salto; parámetros exportados.
- mundo/junco/junco.gd: instancia el cierre y retira la admisión automática por cualquier lado.
- mundo/salbruma/trazado_salbruma.gd: bifurcación a Marismas antes del límite.
- herramientas/prueba_cierre_junco.gd y captura_cierre_junco.gd: comprobación y revisión gráfica con datos independientes.

## Verificación

96 comprobaciones sin fallos: cierre 30, pueblos completos 41, arena/fachadas/barcas 25. Se comprueban todos los tramos a distintas alturas, siete aproximaciones caminando y con saltos repetidos —incluido nado por el río y las esquinas—, margen de todas las rocas con todos los árboles, paso abierto, fundido y aparición habitual. Se conserva la entrada/retorno de Junco y Albor, sus interiores, los siete Krabchio y el embarque físico al Bastión. El bloqueo técnico no interviene en la cámara ni como piso. Se verifican también movimiento/cámara/agua y misión Uscita con las herramientas habituales.

Tres capturas reales en arte_fuente/cierre_junco/revision: paso y lateral desde la cámara jugable, más una inspección del contorno entero. Solo la inspección superior oculta las nubes para poder ver el borde; las tomas jugables mantienen el entorno habitual. Godot/Vulkan/RX 580, sin montajes, ventanas visibles o depurador. No se estima rendimiento a partir de las capturas.

Evidencia local en ../CierreJunco/: validacion_final.log (30/0), pueblos_final.log (41/0), barcas.log (25/0), movimiento.log, encargo.log y capturas_bajas.log. Las tandas previas de diagnóstico no representan el resultado final. Partida personal sin leer o sustituir.

Abrir Jugar_Proyecto_Emblema.cmd y **Continuar**. La entrada sigue en el camino desde Bajíos, entre las rocas; cruzar la línea punteada lleva al pueblo completo.

Cierre verificado: importación 0 ERROR/0 WARNING; movimiento/cámara/agua y Uscita con salida 0, ENCARGO_V2_FINAL true. Se conserva QA-03: cuatro ObjectDB de audio al cerrar la herramienta histórica del encargo. Sin errores o avisos en cierre, pueblos, barcas y capturas.
