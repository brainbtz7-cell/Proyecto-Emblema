# Cruces de acompañantes y juntas de cubiertas · 17/12/2026

[Galería: antes/después, doce capturas y secuencia de movimiento](arte_fuente/cruces_y_cubiertas_20261217/galeria.html).

Revisión preparada y comprobada en `C:/Users/Emi/.codex/worktrees/ajustes-companeros/EmblemaGodot-Revision`, antes de incorporar el conjunto a la carpeta del acceso habitual. Base estable de retorno: `5f19ecd`. Incluye las mejoras de la revisión visual anterior: laúd de transporte más próximo al cuerpo, separación en reposo y globo de Nehemías condicionado a asuntos pendientes.

## Acompañantes

Bardo, Nehemías y Whiskerwolf compartían las mismas huellas con distinta velocidad, por lo que podían cruzarse al recuperar distancia. Ahora utilizan una comprobación común del espacio recorrido y de sus velocidades relativas. Mantienen distancias distintas detrás del jugador; los humanos toman lados diferentes cuando el piso y las paredes permiten abrir la formación, y vuelven a la huella central en pasos estrechos.

Antes de avanzar consultan obstáculos y espacio de los demás. Si no hay un paso seguro, ceden en vez de atravesarse. Las reuniones tras cambios de escenario prueban posiciones libres. No bloquean al protagonista. Los radios, margen y horizonte están concentrados en `personajes/espacio_de_acompanantes.gd`; distancia y separación lateral siguen en el controlador compartido.

La revisión gráfica recorre Albor, Canteras y una esquina de Riscabruna con los tres compañeros activos. En **2.188 pasos físicos observados no se registraron cruces** según los radios de referencia; margen mínimo medido: **7,56 cm**. No se usaron teletransportes de recuperación durante el ensayo de rectas, giros y retorno del comprobador específico. Las capturas permiten contrastar la medida con los modelos.

Se conservan los clips y el apoyo del caminar y el nado de Whiskerwolf. Su prueba verifica reposo, carrera, contacto con el piso, inmersión, presentación en combate y restauración sin duplicados. Se actualizó su preparación antigua para cumplir primero el hito de Junco y recibir la asignación del Maestro, igual que en el juego actual; no se relajó el desbloqueo del Vínculo.

## Cubiertas de Albor

El respaldo original estaba subdividido y demasiado bajo. Ahora genera una superficie continua que cierra las ranuras interiores, conserva los recortes exteriores cóncavos y evita extender un triángulo sobre esquinas que deben permanecer abiertas. La altura se rebaja junto a la cumbrera para dejar a la vista la madera estructural. Se reutilizan textura y normal de paja existentes, con tono más claro, superficies compartidas y caché.

Las fotos del ayuntamiento, viviendas y cobertizo se repitieron después del último ajuste de altura y tono. No se cambiaron las colisiones, rampas, interiores, distribución del pueblo ni terrenos preparados. Los modelos originales permanecen intactos; el respaldo se prepara al instanciar cada módulo y también se aplica en sus previews.

## Verificación

| Revisión | Controles |
| --- | ---: |
| Aventura gráfica, movimiento y tres compañeros | 17 |
| Recaptura final de cubiertas | 5 |
| Evasión, giros y contorno de cubierta | 11 |
| Whiskerwolf integrado: marcha, nado, combate y carga | 42 |
| Albor: recorridos, rampas, muelle, interiores, huida y migración | 56 |
| Detalles visuales y montaje del laúd | 10 |
| **Total de esta revisión** | **141** |

Todos aprobados, sin errores de scripts ni fallos. Registros, posiciones, medidas, CRC de PNG y huellas SHA-256 en la carpeta de evidencia. El comprobador rechaza errores aunque el motor devuelva código cero y exige el marcador final del ensayo. Se conserva la excepción conocida del aviso de certificados raíz de Windows.

La galería usa capturas reales de Godot con Vulkan/Forward+ sobre la RX 580, 1280 × 720. La plaza usa la cámara de juego; vistas generales y detalles usan una cámara de inspección. La secuencia permite reproducir 125 capturas; no equivale a video continuo ni medición de rendimiento. Las imágenes de marcha son previas al último retoque exclusivamente visual de la paja; las vistas de cubiertas sí reflejan ese retoque.

Perfiles independientes, sonido silenciado solo en la instancia de prueba y autoguardado desactivado. Partida habitual intacta. Sin recursos externos, generaciones Meshy ni créditos. Los recorridos revisados no garantizan ausencia de cualquier contacto entre extremos de animaciones en toda posición posible; los radios son aproximaciones de los cuerpos. Canteras conserva su greybox.

## Incorporación y prueba manual

Se traslada la revisión completa después de verificarla, con protección temporal del lanzador durante la copia, comprobación de arranque con perfil temporal y el commit estable anterior disponible. No se hace una mezcla parcial con archivos en edición.

Abrir el acceso habitual, elegir **Continuar**. En Albor revisar las cubiertas, caminar con Bardo y Whiskerwolf, detenerse y cambiar de dirección. Durante una misión de obra apropiada en Riscabruna, comprobar a Nehemías junto a ellos. No hace falta Nueva partida.

Para repetir los ensayos sin ventanas: `herramientas/verificar_revision.ps1`, motor local, `-Script herramientas/prueba_cruces_y_cubiertas.gd -Marca CRUCES_CUBIERTAS_FINAL -LimiteCuadros 20000`. La revisión gráfica requiere autorización vigente: `herramientas/revision_visual_albor_y_compania.gd`; argumento `-- cubiertas` captura solo las cinco primeras vistas y termina sin sobreescribir la telemetría de marcha.
