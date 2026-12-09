# Muestra 3D animé / cómic · 09/12/2026

Estudio histórico solicitado antes de extender una dirección artística nueva. Devolución del 09/12/2026: el creador prefiere el estilo actual y descarta aplicar esta muestra. Se conserva como antecedente; no es la dirección aprobada para la aventura ni una aprobación de los modelos pendientes.

## Abrir y comparar

En la carpeta Emblema, abrir **Ver_Muestra_Comic.cmd**. No abre el editor/depurador. Usa un perfil propio en Codex/MuestraComic20261209/perfil, separado de la partida personal. No crea Jugador, misiones, encuentros o premios y desactiva el guardado automático. El acceso habitual Jugar_Proyecto_Emblema.cmd sigue abriendo la aventura sin este acabado.

- **1 / Actual:** materiales originales de las instancias de esta escena.
- **2 / Cómic:** acabado de ensayo con sombras por bandas y contornos finos.
- **Entorno / Personajes / Rostro**, o **F:** cambiar encuadre.
- Botón derecho y arrastrar: girar. Rueda: acercar/alejar. Esc: cerrar.

Cambiar acabado conserva cámara, geometría, distribución e iluminación de la muestra. «Actual» es una referencia de materiales en esta misma escena; no una captura idéntica del mapa jugable. La muestra no es una nueva ubicación canónica de Salbruma ni un mapa propuesto para Riscabruna.

## Qué se está evaluando

Portavoz actual y Pescador albatros aprobado, con casa principal, árbol costero, juncos, arbusto, rocas, secadero de red, muelle y barca ya presentes en el proyecto. Se evalúan lectura de piel/ropa, paja, madera, arena y contraste con el entorno. No se reconstruye anatomía, rostro, rig o armas. La geometría del Portavoz continúa provisional: un cambio de sombreado no resuelve por sí solo su parecido pendiente con la referencia. Los futuros modelos que aporte el creador podrán compararse con este mismo acabado.

Material nuevo exclusivo de herramientas/muestra_comic: luz en bandas, sombras azuladas, pintura sin brillo plástico, contorno azul oscuro en sólidos y arena clara con menor contraste de textura. Grosor de personajes/entorno e intensidad de sol exportados en la raíz; color de sombra, relleno, saturación y umbrales de bandas expuestos en el shader. El río es una superficie simple de estudio, no un nuevo sistema de agua. No hay assets o texturas externas nuevas.

La adaptación conserva color base, textura, UV/escala, pintura por vértices, recorte alpha y materiales de doble cara. No convierte transparencia mezclada o shaders desconocidos por inferencia: conserva su material original. No agrega contorno a láminas recortadas, evitando bordes rectangulares en hojas/paja. Los materiales fuente se mantienen intactos; se guardan/restauran los overrides de cada instancia para alternar A/B sin acumulación de capas.

## Verificación y capturas

Ver_Muestra_Comic.cmd /comprobar importa y ejecuta diez comprobaciones sin ventana: aislamiento de progreso/guardado, esqueletos, materiales locales, texturas/colores de vértice, contornos, restauración exacta A/B y cámara. Render real de las seis vistas comparativas en segundo plano y fuera de pantalla, sin editor ni depurador; Vulkan Forward+ en Radeon RX 580. Se inspeccionaron los encuadres y los materiales; no hubo ERROR/WARNING en el render final. No se interpreta esta verificación técnica como aprobación artística.

Capturas locales reproducibles en ../MuestraComic20261209/Capturas: entorno_actual.png, entorno_comic.png, personajes_actual.png, personajes_comic.png, rostro_actual.png y rostro_comic.png. Para regenerar, abrir la escena con argumentos de usuario `--sin-guardado --capturar-comic <carpeta_salida>`; al completar guarda las seis imágenes y cierra. La captura pausa las figuras para comparar la misma pose. No modifica recursos del proyecto.

Movimiento/agua y encargo histórico completados con los ensayos existentes; importación y menú habitual sin ERROR/WARNING. QA-03, aviso conocido de ObjectDB al salir de algunos ensayos históricos, sigue abierto. No se modifica project.godot, escenas de aventura, combate, clases, misiones o mapas. Riscabruna continúa esperando el mapa del creador.

Referencia técnica usada para implementar el sombreado: [Spatial shaders de Godot](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html). La muestra usa código propio y los assets locales existentes.
