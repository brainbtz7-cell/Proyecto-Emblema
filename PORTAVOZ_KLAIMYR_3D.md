# Portavoz Klaimyr — primera adaptación 3D

**Protagonista vigente:** el modelo Blender bípedo más alto, con cara triangular y melena larga, sustituye ahora al anterior en exploración y combate. Rig inicial y prueba en [PORTAVOZ_JUGABLE.md](PORTAVOZ_JUGABLE.md). El modelo de deslizamiento permanece solo como antecedente.

**Refinado vigente:** comparación del estudio Blender con la imagen frontal correcta, escamas superpuestas, cresta laminar radial, rostro más anguloso, telas y vendas. Ver [REFINADO_PORTAVOZ.md](REFINADO_PORTAVOZ.md). El contenido histórico siguiente corresponde al modelo funcional anterior.

**Actualización 24/11/2026:** el creador pidió aplicar el refinado orgánico al Portavoz de sus diseños correctos. El nuevo estudio bípedo con cola toma 06_Portavoz_Pose_T/Portavoz reptiliano en pose T frontal.png y está en CATALOGO_KLAIMYR_3D.md. Este documento describe el antecedente funcional con deslizamiento, que sigue en la campaña hasta preparar y validar el rig nuevo. La restricción anatómica sin piernas que figura abajo no se aplica al estudio vigente.

19/11/2026. Pedido aprobado por el creador: preparar una adaptación 3D a partir de las imágenes aprobadas. No se encontró un GLB aprobado de este personaje; el protagonista.glb existente representa al encapuchado provisional y no se reutiliza como Klaimyr.

## Fuente y alcance

Referencia principal: arte_fuente/referencias_aprobadas/portavoz_deslizamiento_aprobado.png, copia intacta de Portavoz - Deslizamiento con cola aprobado.png de la carpeta de referencias aprobadas del proyecto anterior. Se retoman la cola única apoyada en el suelo, armadura pétrea, aletas cobrizas, ojos claros, telas azul verdosas y tridente. No se incorporan piernas, pies ni emblemas nacionales nuevos. La imagen reciente de Downloads con piernas no se tomó como anatomía de esta adaptación.

Esta es una interpretación low-poly inicial para revisar dentro del render pixel 3D, no un modelo final ni una reproducción exacta de cada detalle del dibujo. No se descargaron modelos, paquetes ni servicios externos. La geometría y los materiales de esta adaptación se construyeron dentro del proyecto.

El pedido actual reemplaza para este personaje la antigua restricción del encapuchado sin cola: la fuente aprobada y la autorización explícita permiten representar su cola. El Documento Maestro no se modificó. No se cambian estadísticas, clase, equipo funcional, daño, alcance ni reglas. El tridente y la armadura son representación visual; la ficha numérica v2 existente sigue vigente.

## Implementación y edición

- Escena de arte: jugador/modelos/portavoz_klaimyr.tscn. Puede abrirse sola y sus grupos Cabeza, Torso, Brazos, Cola y Tridente se editan en el árbol. Los materiales usan la luz por bandas existente; los colores se editan en sus ShaderMaterial. Las escalas y posiciones de cada pieza se editan en el Inspector.
- Integración: jugador/jugador.tscn instancia esa escena en Modelo. La cápsula física, el alcance de interacción, la cámara, el polvo y los scripts de movimiento se conservan. La misma instancia visual se copia para la arena; también se conserva el contrato Figura de los gestos legacy.
- Alternativa conservada: jugador/jugador_encapuchado.tscn reproduce el jugador anterior. figura.gd y el GLB original no se modifican.
- Animación: figura_klaimyr.gd hereda el contrato de Figura; deslizamiento y ondulación de cola, respiración, parpadeo, postura de salto, giro del doble salto, aterrizaje y gestos de ataque/guardia sobre el brazo del tridente. No emplea locomoción con pies. Ritmo, ondulación, respiración y amplitud del tridente quedan exportados.
- La cola es una malla continua con aletas. shaders/cola_klaimyr.gdshader deforma progresivamente la punta y mantiene la raíz fija. Cada instancia recibe un material propio: el duelo no altera la fase del modelo en exploración.
- Fuente reproducible: herramientas/construir_portavoz_klaimyr.gd. Genera nuevamente la escena con mallas guardadas como recursos. Regenerar reemplaza la escena generada; conservar una copia si se hicieron retoques manuales.
- Presentación: herramientas/ver_portavoz_klaimyr.gd guarda vistas de tres cuartos y perfil usando el render del juego.

La cola y el tridente no tienen colisiones nuevas. La silueta decorativa es más amplia que la cápsula y puede atravesar bordes cercanos; se conserva la navegación vigente para evaluar primero el aspecto. El ajuste fino del contacto de la cola, proporciones, rig y acabado sigue abierto a revisión del creador. Esta versión usa articulaciones por nodos y deformación por shader, no un rig de huesos para animaciones externas.

## Verificación

- Diez comprobaciones del personaje: contrato Figura, cápsula original, tridente presente, ausencia de piernas/pies, geometría finita, material independiente por copia, aislamiento de animaciones, respuesta del brazo al ataque/guardia, reposo animado y capas físicas.
- Arena v2 completa: movimiento inicial, interacción, preparación, fichas, victoria, retorno, derrota y reintento, cero fallos.
- Recorrido técnico: caminar, saltos, cámara, escalones y reaparición desde el agua.
- Encargo del pescador: siete victorias y entrega correctas, sin premio previo a activar el encargo ni doble conteo. Importación headless: cero ERROR/WARNING. Registros y capturas en la carpeta Codex contigua al proyecto.

## Archivos

Nuevos: referencia aprobada PNG (archivada bajo arte_fuente, excluida de importación por .gdignore), figura_klaimyr.gd y UID, modelos/portavoz_klaimyr.tscn, jugador_encapuchado.tscn, cola_klaimyr.gdshader y UID, construir_portavoz_klaimyr.gd, ver_portavoz_klaimyr.gd, prueba_portavoz_klaimyr.gd y UID correspondientes, este informe.

Modificados: jugador/jugador.tscn y documentos de continuidad. No se modifican mundo, misiones, estadísticas, motor de combate, HUD ni project.godot. Trabajo local, sin publicación remota.

## Corrección de color solicitada

La paleta inicial gris/verdosa queda reemplazada por pedido del creador: naranja tostado #c77a39, placas terracota #8c4725, zonas claras #e5ac69, aletas #e58b32, telas #a35c32, cola #c57a3c y vientre #e2a15e. Ojos claros y tridente metálico conservan contraste. Escena regenerada con la misma geometría y articulaciones. Capturas actualizadas: ../CapturasKlaimyrNaranja/.


## Orejas y definición de cabeza · 23/11/2026

Corregido el descarte desde atrás: las seis placas abiertas de las aletas cefálicas se reemplazan por dos mallas cerradas con frente, dorso, cantos y bisel. Se conserva el descarte normal de caras del shader compartido; no se modifica el render global ni se fuerza un material de doble cara. Silueta de tres puntas y nervaduras inspiradas en la referencia aprobada, manteniendo la paleta naranja. El cráneo pasa de 10 segmentos/5 anillos a 16/8 para suavizar el contorno sin perder el estilo low-poly.

Fuente editable: aleta_cefalica en herramientas/construir_portavoz_klaimyr.gd; contorno, espesor de .055 y relieve ajustables allí. Los dos nodos AletaCefalica-1 y AletaCefalica1 y sus nervaduras también admiten recolocación/escala en el Inspector de la escena generada. Es un refinamiento revisable de la adaptación existente, no arte final. El cuerpo, equipo, estadísticas, cápsula, cámara y animaciones del juego se conservan.

herramientas/ver_portavoz_klaimyr.gd ahora captura siete vistas: tres cuartos, perfil, espalda, espalda elevada y acercamientos de cabeza frontal/trasero/lateral. Capturas antes/después en ../CapturasOrejasAntes y ../CapturasOrejasDespues; cámara real de exploración y combate en ../CapturasOrejasJuego.

Verificación: 14 comprobaciones de contrato/instancias/animación, incluidas mallas cerradas, espesor y orientación exterior de ambas orejas. Se actualizó la prueba heredada de brazo para medir el giro con cuaterniones y aislarlo del controlador moderno de agarres; la arena v2 se probó aparte con ese controlador activo. Arena sin fallos, movimiento/cámara y siete Uscita con entrega correctos. Importación sin ERROR/WARNING. Advertencia heredada de cierre headless documentada en QA-03; las capturas gráficas no presentan errores. La partida personal no se modificó.
