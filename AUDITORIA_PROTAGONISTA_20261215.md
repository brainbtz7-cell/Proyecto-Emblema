# Revisión del protagonista, clases y equipo · 15/12/2026

Chequeo de la implementación real de Godot 4.7.2. El creador generará los modelos 3D después; este pase no solicita generaciones, descargas, compras ni créditos Meshy. Las láminas aprobadas se conservan como referencia.

## Recorrido del hacha corregido

El pendiente del filo atravesando el suelo quedó resuelto para el plano de apoyo del personaje. El corte/recuperación del hacha acotan el descenso con la geometría completa del arma, estabilizan el rumbo al pasar la vertical y conservan ambas manos cerradas sobre el mango. El regreso empieza en la pose final visible, sin reconstruir instantáneamente el reposo. No cambia el daño, el impacto único ni su temporización; mandoble y otras armas conservados. Ajustes y alcance de la corrección en [MODELO_MESHY_KLAIMYR.md](MODELO_MESHY_KLAIMYR.md).

La nueva regresión reproduce −0,732 m de penetración con el ajuste desactivado y comprueba el clip completo en dos alturas/dos orientaciones, más corte normal/intenso y recuperación en tiempo real. 21 controles nuevos; junto a modelo/presentación/dedos, **329 aprobados**, sin errores de script observados (permanece el aviso de certificados del entorno). Banco gráfico autorizado inspeccionado y cerrado; capturas en `Codex/Revisiones/Hacha_Recorrido_20261215/Capturas`. No se modificó el GLB, la partida habitual ni se hicieron importaciones/generaciones. La referencia de suelo es el plano de apoyo de los pies; no se afirma colisión del arma con todos los objetos o relieves del escenario.

## Dedos cerrados y eje de palma corregido · actualización posterior

El creador pidió resolver el cierre real, no limitarse a colocar la palma. Se añadieron dos formas de cierre/apertura con flexión de dedos y oposición del pulgar en la malla fuente, sin cambiar topología, UV, texturas, rig corporal o acciones. Se corrigió el eje de agarre: Z es el ancho de la palma de este modelo y X su grosor. El giro excesivo de muñeca se reparte hacia el antebrazo conservando el agarre.

El cierre responde al equipo, libera manos en nado y las que no sostienen objeto; en el arco la mano de cuerda sólo cierra durante el tiro. Cortes conservan dirección del clip original antes del ajuste de muñecas, su plano de codos y sus tiempos/impacto único. Son deformaciones colectivas, no control individual de falanges. Ajustes y fuente reproducible en [MODELO_MESHY_KLAIMYR.md](MODELO_MESHY_KLAIMYR.md) y `arte_fuente/agarres_meshy_20261215/`; el radio está calibrado para los mangos temporales actuales y se revisará al recibir modelos de armas diferentes.

Banco gráfico autorizado inspeccionado y terminado; capturas en `Codex/Revisiones/DedosMeshy_20261215/Final/` y validación final de corte en `MandobleValidado/`. **308 controles finales aprobados**: 106 del modelo, 141 de presentación/clases y 61 de dedos, sin errores de script observados; aviso de certificados del entorno. Importación aislada de un GLB, sin importación global, generaciones Meshy, créditos o partida habitual. Los apartados inferiores son antecedentes cuando indican cierre de dedos todavía pendiente.

## Corrección del reposo del Bárbaro tras captura del creador

La corrección anatómica anterior resolvía longitudes/contacto, pero no el reposo alto del mandoble. Se mantenían las clavículas de la pose T en el neutral y objetivos de manos de una guardia pesada. Se corrigió el neutral con descenso de clavículas de 10°, sin tocar la pose de enlace, y se añadieron objetivos de reposo bajos, codos hacia abajo y apoyo de segunda mano dentro del mango. Mandoble: separación de palmas de 18 cm; hacha: 26 cm. La mano izquierda queda orientada al lado opuesto del mango. El transporte en marcha pesada ya no añade los 20 cm de elevación de las astas: usa 2 cm y apoyo de 18 cm. Todo es editable.

No es necesario volver a generar el cuerpo por haber partido de pose T: lo corregido es cómo se construye la animación neutral y se eligen los agarres. El descenso de clavículas se aplica al reposo neutral compartido; los objetivos bajos y codos específicos sólo al Bárbaro Meshy. Los clips nativos de hacha/mandoble no se editaron. El polo de reposo no se impone al nadar o estar en el aire. El rig todavía no permite cerrar todos los dedos sobre el mango; no se declara resuelto ese límite con una rotación de muñeca.

Revisión gráfica aislada autorizada en continuidad del chequeo: mandoble y hacha desde frente/lado/espalda, y su marcha. Muestras en `Codex/Revisiones/Barbaro_Reposo_20261215/`, con `MandobleFinal` como comparación vigente. Ambas ejecuciones terminaron. **106 + 141 controles finales aprobados**; se agregan pruebas de hombros bajos respecto de T, codos/manos bajos y colocación de ambas palmas dentro del mango, bajo la guarda y con orientación opuesta. Sin errores de script observados; persiste el mensaje de certificados del anfitrión. Detalle de parámetros en [MODELO_MESHY_KLAIMYR.md](MODELO_MESHY_KLAIMYR.md).

## Revisión gráfica posterior autorizada

El creador autorizó expresamente usar el debugger en vivo para continuar este chequeo. Se ejecutó el motor con ventana y Vulkan/Forward+ sobre el modelo real, con perfil temporal, audio Dummy y límite de 60 FPS. No se abrió la partida habitual ni se modificó la regla general de pedir permiso para futuras revisiones gráficas. La herramienta de control de ventanas no pudo inicializarse; la observación se hizo mediante capturas del propio motor durante las ejecuciones gráficas, sin afirmar una inspección del panel Debugger del editor.

El banco `herramientas/revision_visual_equipo_meshy.gd` muestra suelo/sombras, las diez combinaciones en reposo y guardia, una estocada baja y muestras de marcha de lanza, Muro y arco desde delante/detrás. Usa una sola figura, termina automáticamente y no carga la aventura. Admite `--salida=<carpeta>` y `--arma=<identificador>` tras `--`; no forma parte del arranque normal ni autoriza por sí mismo a ejecutar ventanas. Capturas y registros en `Codex/Revisiones/Auditoria_Visual_20261215/`.

### Ajustes confirmados e incorporados

- **Extensión de brazos:** la estocada baja observada llegaba a multiplicar las longitudes locales de antebrazo/mano por 1,482. El equipo ahora se aproxima mediante una traslación común de ambos agarres dentro del alcance anatómico, sin deformar el mango ni separar una palma. La muestra gráfica posterior y todas las poses procedurales del control ampliado se mantienen en aproximadamente 1,071 o menos. `extension_de_agarres=1.08`, editable en el perfil, incluye un pequeño margen técnico; no equivale a eliminar todo estiramiento. El límite antiguo de 1,5 permanece como respaldo del solucionador y no se declara revisado en todos los fotogramas de los cortes nativos.
- **Escudo y arco en marcha:** el giro de la palma del clip sin equipo podía llevarlos casi horizontales. Ahora conservan una orientación vertical y acompañan la posición de la mano; el ajuste de muñeca sigue resolviendo el contacto.
- **Armas de una mano:** maza/hojas se transportan hacia abajo para liberar el hombro; la vara y el mango de látigo mantienen eje hacia arriba. Las bases de agarre siguen al objeto; no se fuerza una rotación de muñeca heredada del clip sin equipo.
- **Armas largas:** eje de transporte inclinado hacia el exterior del cuerpo, evitando el cruce hacia la cresta que mostraba el eje anterior. Las dos manos conservan apoyo sobre el mango. Ejes y separación siguen siendo editables.

No se alteran cuerpo, mallas de prendas, texturas, cápsula, cámara de aventura, alcance mecánico, daño ni turnos. Tampoco se agregan clips o modelos externos. El cambio anatómico queda en `FiguraPortavozMeshy`; las figuras anteriores no reciben esa proyección.

Verificación final del pase: **106 controles** de `prueba_portavoz_meshy.gd` y **127 controles** de `prueba_presentacion_clases_meshy.gd`, ambos con cero fallos. La segunda incorpora carrera sin extensión excesiva, escudo/arco verticales y límite anatómico en las veinte poses procedurales para cada combinación. Sin errores de script observados; persiste el mensaje del almacén de certificados de Windows. Además se inspeccionaron capturas antes/después y una nueva muestra final de Muro con maza hacia abajo. Las ejecuciones terminaron y no se dejó un proceso de revisión abierto.

### Lo que sigue pendiente

Los dedos siguen sin cerrarse sobre el mango: requiere completar el rig/pesos, no otro desplazamiento de la palma. Las muestras no revelan una nueva rotura grande de peto/hombros, pero no certifican ausencia de toda intersección en todas las animaciones. El banco de marcha usa suelo plano: pendientes, escaleras y apoyo individual del pie todavía necesitan revisión en la aventura. Varias acciones siguen siendo procedurales y no se han sustituido por animaciones específicas de cada arma. Se conservan los límites del apartado siguiente que no fueron resueltos expresamente aquí.

## Problemas reproducidos y corregidos

### Las manos podían seguir un punto equivocado

`ArmaDelGuerrero.portar()` mueve los nodos auxiliares de palma para acompañar el clip de marcha. La siguiente pose calculaba la orientación del brazo auxiliar con una posición inicial, pero dejaba su nodo Mano en la posición modificada. Así se podía mantener contacto con ese punto auxiliar mientras la empuñadura física quedaba lejos. Cambiar el objeto durante la marcha podía guardar además esa posición alterada como nuevo reposo.

Se restaura la posición local original de cada palma antes de resolver la pose. El montaje neutral se conserva en el propio nodo Mano, también al reequipar o duplicar el modelo. Las posiciones originales de las escenas continúan siendo editables.

La prueba ampliada mide contra el objeto: empuñadura derecha, centro del arco izquierdo, maneral del escudo, daga secundaria y eje del mango de las armas de dos manos. Antes fallaban las diez combinaciones en carrera y después de detenerse, con separaciones de hasta unos 73 cm en la muestra. Después quedan por debajo de la tolerancia de 1,5 cm, también al reequipar en marcha. Esto comprueba contacto geométrico; no demuestra ausencia de todas las intersecciones de malla.

### Pícaro y Domador atacaban desde fuera del alcance visual

La separación inicial estándar de la arena ronda los 6,81 m. Duelista/Asesino sólo avanzaban 17 cm y Domador permanecía en su puesto. La muestra registraba impactos a 6,64/6,81 m, aunque el alcance visual declarado es de 0,72/0,48/1,90 m para espada, dagas y látigo.

Ahora cierran la distancia durante la preparación visual, ejecutan su gesto y regresan a la posición inicial. El cálculo común respeta el alcance ya declarado y transforma las coordenadas si el rival pertenece a otra jerarquía. No retroceden para buscar distancia si ya están al alcance. Velocidad, tiempos mínimos y paso final del Pícaro son editables en los scripts de gestos.

Sólo se mueve el modelo de la arena: no cambian tiradas, daño, iniciativa, acciones, recompensas, cuerpos de exploración o posición mecánica del encuentro. Los gestos siguen notificando un único impacto. En Asesino la segunda daga conserva su segundo gesto visual sin duplicar daño.

### Descripción del Domador desactualizada

La selección anunciaba todavía que sólo estaba integrada la primera cacería. El kit ya contiene Uscita, Escarión, Krabchio y Desgarracarnes especiales. Se actualizó la descripción para reflejar Acoso y las órdenes implementadas, indicando que el modelo del compañero espera integración.

## Estado comprobado por clase

| Clase / variante | Equipo inicial actual | Presentación actual |
|---|---|---|
| Guerrero · Especialista | Lanza; tridente como alternativa del estilo | Estocadas procedurales y agarre de dos manos; conservan sus gestos diferentes |
| Guerrero · Bárbaro | Mandoble; hacha como alternativa del estilo | Cortes importados `Charged_Slash` / `Attack`; no se sustituyen por estocadas |
| Clérigo · Muro | Maza y escudo | Corte procedural, escudo con maneral y mano izquierda orientada para sujetarlo |
| Clérigo · Asedio | Vara larga y escudo | Proyectil desde `SalidaMagica`, aura y otros efectos existentes; no usa el corte del hacha |
| Pícaro · Duelista | Espada corta y daga | Aproximación corregida, ataque y regreso; guardias/Parry conservados |
| Pícaro · Asesino | Dos dagas | Aproximación corregida y dos gestos visuales dentro del impacto existente |
| Explorador · Domador | Látigo | Aproximación corregida, correa articulada y respuesta abstracta del compañero |
| Explorador · Cazador | Arco | Tensado, flecha en vuelo, destensado; mano izquierda sostiene el arco |

Las ocho opciones están en el catálogo jugable y conservan clase, variante y arma al restaurar sus datos. Se verifica el rechazo de un arma inexistente para cada una. Guerrero sigue bloqueando armas de estilos no aprendidos o sin técnica confirmada; cambiar entre los aprendidos conserva la clase. Este chequeo no agrega clases ni habilita cambios de clase.

## Protagonista, armaduras y copias

- Modelo Meshy del creador activo, con sus materiales y normales, 35 huesos y doce clips originales más reposo neutral. No se altera el diseño corporal en este pase.
- Marcha, carrera, transición al aire/aterrizaje y reposo comprobados con las diez combinaciones, incluso con orientación girada y cambio de objeto durante la marcha. El clip no añade un segundo desplazamiento al controlador.
- Cuatro prendas detalladas ya montadas: torso/hombros, arnés abierto de cabeza, brazales y protección de cola; conservan ranuras, propiedad y Defensa. La prueba existente comprueba montaje/texturas, quitar/reequipar y copias.
- La arena y el retrato de inventario usan el modelo actual. El esqueleto y la biblioteca de animación de la copia son independientes; el retrato queda congelado y sin locomoción/audio propios.
- Natación oculta el equipo y lo restaura al salir; la cápsula y las mecánicas de movimiento existentes se conservan.

## Ajustes pendientes, en orden recomendado

1. **Clips específicos de arma sobre este rig.** Fuera de los dos cortes pesados y locomoción, buena parte de las acciones mantiene una presentación procedural. Priorizar lanza/tridente, maza/escudo y daga/espada; después tiro de arco y látigo. No asignar el mismo corte a todas las armas. Aprovechar los clips originales sólo tras ajustar su orientación, contacto y recuperación.
2. **Refinamiento del agarre.** El cierre colectivo ya está implementado mediante deformaciones de malla. A futuro, un rig por falange permitiría gestos de dedos independientes; al recibir armas con mangos diferentes habrá que ajustar su radio y revisar nudillos/garras de cerca.
3. **Revisión visual de prendas en más movimientos.** El alargamiento excesivo de las poses procedurales quedó corregido mediante aproximación anatómica en la revisión posterior superior. El límite 1,5 sigue como respaldo, especialmente para clips nativos todavía sin auditoría completa de deformaciones. Continuar verificando hombros, brazales, cola y rodillas en ataques, carrera y nado; no se declara resuelta toda superposición de superficies.
4. **Pies y acciones sin clip específico.** La marcha/carrera usan clips nativos, pero el adaptador Meshy no aplica la corrección individual de suelo del modelo anterior. Revisar visualmente pendientes/escalones, deslizamiento al frenar y apoyo durante ataques. Salto, natación, defensa y reacción a impactos aún tienen componentes provisionales.
5. **Sustituir armas temporales al recibir los modelos.** El juego conserva geometría procedural; las once láminas aprobadas todavía no son once modelos integrados. Ajustar origen, escala, ejes y empuñaduras de cada entrega sobre el protagonista; conservar los dos agarres del asta, el maneral del escudo y la salida mágica. Cuerda, flecha y correa flexible siguen necesitando animación propia.
6. **Compañero del Domador.** Sus cuatro fases base/N4/N7/N10 tienen referencias separadas para Meshy. El efecto abstracto y el HUD actuales no constituyen su modelo animado ni un sistema de evolución visual integrado. Esperar las entregas 3D para montarlo y revisar transiciones.

Estos pendientes distinguen trabajo artístico/de animación de reglas ya integradas. No se agregaron habilidades, cifras de balance ni hitos de progresión nuevos. La prioridad siguiente recomendada es ajustar poses y clips de armas al protagonista actual, antes de multiplicar apariencias.

## Verificación inicial sin ventanas y límites

Cuatro verificaciones breves, secuenciales, exclusivamente `--headless`, audio Dummy y perfil temporal en `Codex/Revisiones/Auditoria_Protagonista_20261215/PerfilPrueba`:

| Comprobación | Resultado final |
|---|---|
| `herramientas/prueba_portavoz_meshy.gd` | 106 controles, 0 fallos |
| `herramientas/prueba_presentacion_clases_meshy.gd` | 104 controles, 0 fallos |
| `herramientas/prueba_cazador_presentacion.gd` | 20 controles, 0 fallos |
| `herramientas/prueba_paneles_clases_n4.gd` | 15 controles, 0 fallos |

Total: **245 controles aprobados**. La nueva prueba reprodujo primero el fallo de alcance y después el de contacto físico; los registros anteriores se conservan fuera del repositorio junto a los finales. No se confunde el contacto de un proxy con el de una pieza visible.

Sin errores de script observados en estos controles. El entorno imprime al iniciar `Failed to read the root certificate store` desde Windows; es un error del almacén de certificados del anfitrión, no una verificación limpia de todo el registro. Los procesos finalizaron con código 0 tras las correcciones.

En ese primer pase no se abrió debugger, editor, juego ni capturas fuera de pantalla. No se ejecutaron importación global, recorrido completo del mapa, simulaciones numerosas de balance ni pruebas pesadas. La revisión gráfica autorizada posterior se detalla al principio de este documento; no abarca todos los materiales o movimientos de la aventura. El perfil de partida habitual no se utilizó.

## Archivos del pase

- `efectos/arma_del_guerrero.gd`: restauración y conservación del montaje de palmas.
- `efectos/gestos_de_combate.gd`: destino común de contacto visual.
- `efectos/gestos_duelista.gd`, `efectos/gestos_domador.gd`: acercamiento/retorno y ajustes expuestos.
- `nucleo/catalogo_de_clases.gd`: texto vigente del Domador.
- `herramientas/prueba_presentacion_clases_meshy.gd`: regresión del actor/objetos reales y de las ocho variantes.
- Este informe y entradas en los documentos vivos/guías del modelo y armas.

Sin cambios a GLB, texturas, escenas grandes, `project.godot`, reglas de combate o formato de guardado. Sin publicación remota.


## Lote de armas y protección ampliada · 15/12/2026

**Armas Meshy y recorridos · 15/12/2026:** generado e integrado el lote aprobado de once piezas T3 + Meshy 7 PBR 2K: 231 créditos exactos, saldo 1091 → 860. Catálogo compartido por exploración, combate e inventario; escudo/daga reutilizados, cuerda/flecha/correa conservadas. Montaje en metros y materiales adaptados. Separación visual de cuerpo/apoyo, recuperación del mandoble y orden de procesamiento corregidos; dedos/agarres/reglas preservados. [Guía, ajustes, procedencia y límites](objetos/modelos/armas/LEEME.md). Perfil temporal y revisión gráfica autorizada; no se abrió la partida habitual ni se publicó en GitHub. Esta autorización de producción sustituye la pausa histórica del lote.

El cuerpo GLB, sus UV/texturas y los clips originales siguen intactos. La protección parte de secciones de las mallas de equipo visibles y envolventes del cuerpo animado; aproxima ambos agarres sin deformar el mango y abre las poses que lo requieren. Hacha mantiene su rumbo corregido; mandoble comparte control de apoyo y regreso desde la pose visible. Hay una única secuencia de pose/protección/IK: el arma no sobrescribe el ajuste de la figura en un procesamiento posterior. Las piezas secundarias conservan independencia. La comprobación del apoyo vuelve a verificar cuerpo y alcance; no vuelve a imponer un rumbo que atraviese el torso. Parámetros en PerfilAnimacionesMeshy. Detalles, originales/IDs y tamaños en la guía enlazada.
