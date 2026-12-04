# Puerto Albor · continuidad del estilo aprobado

> Regla vigente del 04/12/2026: Junco y Albor son escenarios completos, sin divisiones interiores. Exploración costera y vistas de acceso actualizadas. Ver PUEBLOS_Y_COSTA.md. Las secciones anteriores que describen tres etapas de Junco son antecedentes reemplazados.

Fecha: 04/12/2026. Godot 4.7.2 / Forward+, rama local codex/revision-github-2026-11-22.

## Alcance

El creador eligió continuar con Puerto Albor y sus interiores tras aprobar Junco. Se adapta la arquitectura original de paja, entramado y galerías al pueblo existente. Las cinco viviendas mantienen posición, planta, giro y cuerpos de colisión históricos. La taberna conserva su edificio de 6,8 × 5 m, tabernera albatros, descanso, reposición y persistencia. Se entra caminando; la cámara interior usa 35° y recupera el encuadre exterior al salir.

La distribución sigue siendo la de Albor: calle, puesto de comercio, instructor, vecinos, patio del líder y embarque hacia el Cayo. No se copia el plano de Junco, no se aísla Albor en tres etapas ni se trasladan misiones. El líder continúa en su patio narrativo; sus muros, portón y apertura por testimonios mantienen la física y la lógica existentes. Las viviendas decorativas sin ocupantes siguen cerradas. Nuevos interiores habitados se harán al definir su ocupante y servicio.

La revisión detectó además un fallo previo de creación de los rivales de intriga: entraban al árbol antes de asignar su posición y tomaban el origen del mapa como hogar. Se asigna primero su lugar real; así el sicario y el profeta, configurados sin paseo, permanecen en su encuentro. No cambian sus atributos, diálogos, reglas ni requisitos.

## Aspecto y cámara

- Cinco fachadas de entramado/junco con paja y postigos; taberna con fachada abierta y galería transitable.
- Barca original más definida en los mismos dos amarres. Muelles, mercado, mobiliario de taberna y patio reciben materiales básicos PBR locales. Los colliders de muelles y patio no se sustituyen.
- Suelo de arena compactada y vegetación de borde con texturas originales. El suelo visual copia exactamente los triángulos del terreno nativo y se separa 1,2 cm: no tiene colisión ni modifica alturas, dimensiones, agua o navegación.
- El pasto histórico se retira solo del recinto de Albor. Juncos, matas, árboles bajos, rocas y cargas se agrupan fuera de la calle y puntos de interacción, sin añadir colisiones decorativas.
- Las cubiertas que cruzan la visual de la cámara se retiran y recuperan al apartarse. El corte de galería de los servicios reconoce también los sufijos que Blender añade a las piezas.
- Exterior con cámara habitual de aventura, sin imponer un encuadre superior. Acabado definido/MSAA 4× y luz compartida con Junco; SSAO desactivado localmente por la incompatibilidad visual ya observada en la RX 580.
- Un gestor visual común selecciona Junco o Albor y restaura el perfil original al salir de ambos. El duelo usa el mismo perfil del lugar de origen; no cambia su motor, acciones o recompensas.

## Probar

Abrir `Probar_Puerto_Albor.cmd`. Inicia una partida de ensayo separada, con los siete encargos de Junco entregados y los de Albor todavía disponibles según sus requisitos. No carga ni sobrescribe el guardado habitual. La aventura normal también contiene esta adaptación.

Controles habituales: movimiento y cámara, E para interactuar, I inventario, M mapa, Tab diario. Entrar por la galería central de la taberna para hablar y descansar. El bote al Cayo sigue requiriendo el encargo correspondiente.

## Procedencia y edición

Sin compras, descargas ni paquetes nuevos. Se reutilizan CasaPequena, CasaTaberna, BarcaCostera, SecaderoDeRed, Cargas, ArbolCostero, Matorral, Juncal y Roca de la biblioteca original `mundo/junco_muestra/modelos`, con fuentes Blender y texturas ya incluidas en `arte_fuente/junco_muestra`. La apariencia sigue siendo una adaptación revisable, no una definición nueva del canon ni arte final.

`mundo/albor/albor.tscn` organiza la adaptación. Su script expone recinto visual, margen, semilla, densidad y ambiente; genera grupos VegetacionDeBorde, RocasDeOrilla y UtileriaDePesca. Las posiciones históricas de servicios y habitantes siguen en salbruma.tscn. La arquitectura cerrada sigue las plantas originales de elementos_de_salbruma.gd. `mundo/edificios/fachada_de_junco.gd` comparte el montaje de fachada/galería con Junco sin duplicar servicios.

## Archivos

- Nuevos: `mundo/albor/` (escena, adaptación, shader de suelo y corte de cubiertas), `mundo/perfil_visual_regional.gd`, `mundo/edificios/fachada_de_junco.gd`.
- Integración: `mundo/salbruma/salbruma.tscn` (recurso y una instancia de Albor), `elementos_de_salbruma.gd`, `pasto_de_salbruma.gd`, `mundo/edificios/taberna_costera.gd`.
- Corrección localizada de creación de rivales: `mundo/salbruma/intriga_de_albor.gd`.
- Reutilización: `mundo/junco/junco.gd`, `corte_de_galeria.gd`, `interfaz/arena_de_combate.gd`, `entorno_de_combate.gd`.
- Ensayo/revisión: `Probar_Puerto_Albor.cmd`, herramientas `ensayo_albor_costero.gd`, `prueba_albor_costero.gd`, `captura_albor_costero.gd`; capturas en `arte_fuente/albor_costero/revision`.
- Comprobaciones existentes actualizadas: prueba_interiores_junco espera el nuevo encuadre de Albor; prueba_intriga_albor comprueba seguimiento en la plaza real de Junco; prueba_albor_encargos consulta el terreno de cada región en vez del Junco histórico.
- Continuidad: este informe, ESTADO_Y_PROXIMOS_PASOS.md, LEEME.md, PENDIENTES_DOCUMENTACION.md y CAMBIOS_CODEX.md.

Las cuatro capturas distinguen conjunto de inspección de cámara jugable. Las pruebas se realizan sin depurador ni ventanas visibles, usando archivos temporales en la carpeta de trabajo. No se modifica project.godot ni el Documento Maestro. No se publican cambios remotos.

## Verificación

430 comprobaciones contadas sin fallos: adaptación visual/recorrido/perfil 43, primera tanda de Albor 87, intriga 104, tienda 36, tabernas 53, tres etapas de Junco 78 e interiores de Junco 29. Incluyen puertas caminando, E, descanso/reposición, guardar/continuar, comercio, siete Krabchio, bote, investigación completa y profeta, transiciones y restauración gráfica al alternar ambos pueblos/exterior. Comprobado el hogar real del sicario. La importación final registra 0 ERROR / 0 WARNING y el ensayo directo ALBOR_ARRANQUE true con las tres primeras ofertas de Albor disponibles.

Cuatro capturas de Godot reales revisadas, RX 580 / Vulkan Forward+, resolución 3D completa. Las tres vistas de juego conservan la cámara exterior habitual o su interior transitable; la vista general es solo inspección de arquitectura con cubiertas completas. No se deducen FPS de imágenes quietas. La costa, el agua y las zonas ajenas al pueblo conservan su alcance anterior: la mejora no se presenta como un pase gráfico global.

Movimiento/cámara/agua y encargo Uscita completos, salida 0 y ENCARGO_V2_FINAL true. La herramienta histórica de movimiento conserva QA-03: cuatro objetos de audio informados al cerrar (ya documentado antes de esta tarea); no es un error de importación ni un fallo nuevo de Albor. Las herramientas nuevas, las capturas y el ensayo no registran errores.

## Aventura completa · 04/12/2026

La adaptación forma parte de la misma Salbruma que abre el menú habitual. Para jugar desde el inicio o continuar el progreso real, usar `Jugar_Proyecto_Emblema.cmd` en la carpeta Emblema, no el ensayo de Albor. Sus siete encargos mantienen la secuencia: gruta/arena/siete caparazones, investigación, testigo, regreso con el jefe y profeta. La cadena previa de Junco y las aceptaciones requeridas para gruta/Cayo siguen activas. El interior de taberna y las misiones se reconstruyen al Continuar, conservando vida, experiencia y equipo.

La revisión no duplica pueblos, misiones ni recompensas. Se comprueba el acceso desde el menú real y se actualizan las instrucciones para distinguir aventura completa de ensayos. Los datos de prueba se guardan únicamente en archivos temporales.

Validación de integración: 33 comprobaciones de aventura por el menú, 399 de desbloqueos y 52 del Bastión sin fallos; primera tanda e investigación completa de Albor terminadas; movimiento/cámara/agua y encargo Uscita completos (ENCARGO_V2_FINAL true), salida 0. Lanzador habitual /comprobar correcto: importación y menú sin errores ni advertencias. QA-03 heredado aparece al cerrar herramientas históricas (objetos de audio), sin errores nuevos de compilación. Todas las partidas usadas son temporales.
