# Nuevo protagonista Klaimyr de Meshy

**Locomoción · revisión visual autorizada completada · 15/12/2026:** jugador real con armadura y manos libres, reposo/marcha/carrera/freno/giros vistos desde frente, perfil y espalda. No se observó retorno a T ni giros bruscos de muñeca en las secuencias revisadas. Video de 22,97 s y diez capturas; prueba y conversión cerradas, perfil habitual intacto. [Resultado, video y límites](LOCOMOCION_SIN_ARMAS_20261215.md). Manos abiertas de Running y futuros clips de descanso quedan para refinado. Sin cambios jugables adicionales; el pendiente de permiso visual del antecedente inferior queda resuelto sólo para esta revisión.

**Locomoción sin armas · 15/12/2026:** estabilizados los cambios reposo/marcha/carrera, fase compartida del paso y mezclas en segundos reales. La figura recibe velocidad real y queda en reposo contra una pared. 56 controles breves sin ventanas aprobados; clips/modelo, combate y guardado conservados. [Parámetros, evidencia y límites](LOCOMOCION_SIN_ARMAS_20261215.md). **Pendiente revisión visual en movimiento con autorización expresa**; no presentarla como realizada. Reiniciar sin nueva partida.

**Manos libres y fauna para Meshy · 15/12/2026:** armas ocultas en exploración y retrato de equipo, sin forzar sus agarres sobre brazos/muñecas; configuración y arena de combate conservadas. 37 controles sin ventanas aprobados. [Referencia anatómica y alcance](REFERENCIAS_DE_MOVIMIENTO_Y_ARMAS_GUARDADAS.md). [Fauna: cuatro vistas individuales por especie](arte_diseno/fauna/vistas_meshy_20261215/LEEME.md), con Serrabeak de alas recogidas hacia atrás por corrección del creador; sin producir 3D ni gastar créditos Meshy. **Provisional:** ocultación en lugar de fundas físicas; reposo generado y detalles no visibles reconstruidos en las referencias. Agarres de combate pendientes de revisión artística, no declararlos resueltos.

**Revisión visual de Domador y Whiskerwolf · 15/12/2026:** salida circular continua del látigo y recuperación; portado largo adelantado y bajo; compañero con reposo animado, apoyo dinámico y seguimiento gradual. Caminar/nado fuente conservados. 329 controles aprobados y revisión gráfica expresamente autorizada, en perfil aislado; video de 38,8 s incluido. [Cambios, parámetros y límites](REVISION_DOMADOR_WHISKERWOLF_20261215.md). Sustituye la elevación fija de 9 cm y el reposo congelado de la integración inicial. Reiniciar sin nueva partida; sin cambios de reglas, modelos o créditos.

Fecha: 14/12/2026.

**Brazos bajos y látigo · 15/12/2026:** corregido el reposo T y la vuelta a objetivos altos al detenerse. Brazos bajos desde la primera pose y al caminar con las diez combinaciones; agarres, dedos, guardias y cortes conservados. Correa con caída e inercia en espacio mundial, longitud constante y despliegue/retorno, manteniendo mango Meshy. 285 controles sin ventanas aprobados; aviso de certificados, sin errores de script/materiales/UID observados. [Causas, parámetros y límites](REPOSO_Y_LATIGO_20261215.md). Reiniciar el juego, sin nueva partida. Sin modificar modelos, reglas o Whiskerwolf; sin importaciones, créditos ni debugger.

## Recorrido del hacha sobre el suelo · 15/12/2026

Resuelto el pendiente de penetración del remate. El ajuste se limita al hacha durante su corte nativo y recuperación. Se miden las esquinas de todas sus mallas rígidas (filo, cabeza, asta y pomo), se acota el descenso alrededor de la empuñadura y se conserva el agarre de ambas palmas. No se oculta, recorta ni achica el arma. La orientación horizontal mantiene continuidad al pasar la vertical; después se aproxima el conjunto al alcance de los brazos, sin deformar el mango. Si hace falta, una elevación común de ambos agarres conserva la separación del apoyo.

La vuelta parte ahora de la pose visible final del clip: puntos de mano y orientación del filo se mezclan hacia el reposo bajo. Esto evita reconstruir de golpe la postura anterior. El cierre de dedos y el centro/eje de palma no cambian; ambos cortes siguen notificando un solo impacto. Duración, fracción de contacto, daño, turnos, regreso del personaje, mandoble y demás armas conservados. No se editaron GLB, texturas, clips fuente, escenas de aventura ni guardado.

En `PerfilAnimacionesMeshy` son editables `proteger_recorrido_hacha`, `margen_suelo_hacha` (6 cm), `velocidad_rumbo_hacha` (540°/s) y `umbral_vertical_hacha` (0,35). La referencia es el plano de apoyo a la altura de los pies del personaje, no el Y=0 global; no es una nueva colisión contra rocas, muebles o relieves arbitrarios bajo cada punto de la hoja.

Verificación: la prueba nueva reproduce primero un mínimo de −0,732 m sin corregir. Con el ajuste, todos los fotogramas muestreados del clip mantienen el arma completa sobre el plano de apoyo, con las palmas acopladas. Se revisa en dos alturas (0/0,85 m), dos orientaciones y ejecución normal/intensa completa, incluida la recuperación. En las ejecuciones medidas el mínimo queda aproximadamente a 14 cm; el margen de 6 cm es un mínimo, no una altura fija. **106 + 141 + 61 + 21 = 329 controles finales aprobados**, sin errores de script observados; persiste el mensaje de certificados de Windows.

Revisión gráfica autorizada en continuidad del mismo chequeo, con captura de impacto, remate tardío y reposo. Archivos en `Codex/Revisiones/Hacha_Recorrido_20261215/Capturas/`, registros/perfil temporal en esa carpeta de revisión. Procesos terminados, partida habitual intacta. El pendiente inferior se conserva como antecedente resuelto. Sin Meshy, importaciones o publicación remota.

## Cierre real de dedos incorporado · 15/12/2026

Sustituye la limitación de manos siempre abiertas descrita en los antecedentes inferiores. Se añadieron dos deformaciones reversibles a la malla original: `AgarreDerecho` y `AgarreIzquierdo`, con flexión de dedos y oposición del pulgar. Son formas de apertura/cierre colectivas, no nuevos huesos para animar cada falange por separado. La fuente conserva sus 9.918 vértices, UV, materiales/texturas, 35 huesos y doce acciones; se afectan 266/255 vértices de mano respectivamente. El `.blend` original está intacto; la copia modificada y el informe completo están en `Codex/Revisiones/DedosMeshy_20261215/`.

Había también una orientación incorrecta: el ancho de esta palma corresponde al eje local Z, mientras se venía alineando X (grosor) con el mango. Ahora el mango cruza Z; el centro de cierre se refleja según la mano y la geometría reflejada enfrenta las palmas sin la inversión especial anterior del escudo/Bárbaro. Si el giro de muñeca excede 55°, se reparte hacia el antebrazo manteniendo posición/orientación global final de la palma.

El cierre se mezcla en 0,14 s al tomar equipo, se abre al nadar y deja libre la izquierda del látigo o la derecha del arco en reposo. La mano de cuerda se cierra durante tensado/soltado. Copias de inventario/arena tienen valores independientes; el retrato congelado recibe la pose final. Durante los cortes pesados se conserva el eje original del clip, capturado antes del ajuste de manos; ambas palmas se orientan al mango usando el plano de codo nativo. No se cambiaron clips, tiempos de contacto, daño o turnos.

Reproducción: `herramientas/blender/cerrar_manos_meshy.py -- --fuente=<guardian_preparado.blend> --trabajo=<carpeta>` ejecutado por Blender. Ajustes de radio/apertura/ángulos en `arte_fuente/agarres_meshy_20261215/ajustes.json`, procedencia/hash en esa misma carpeta. El centro de agarre del perfil debe corresponder al radio e inicio de dedos al regenerar. El radio está calibrado para las empuñaduras temporales actuales; al incorporar armas 3D diferentes se revisará su encaje. El modelo puede requerir refinamiento manual de nudillos/garras en primeros planos; no se afirma un rig independiente de dedos ni ausencia de cualquier intersección con futuros equipos.

Se importó únicamente este GLB/texturas en un proyecto temporal, conservando los UID de texturas existentes. No se hizo importación global ni se modificaron las imágenes. Banco gráfico autorizado: diez combinaciones, reposos/guardias, muestras de marcha, detalles y cortes/retorno; conjunto en `Codex/Revisiones/DedosMeshy_20261215/Final/`. El contacto del mandoble se volvió a validar con su dirección nativa en `MandobleValidado/`. Ejecuciones finalizadas; partida habitual intacta, sin generaciones Meshy o créditos.

Verificación final: **106 + 141 + 61 = 308 controles aprobados**, sin errores de script observados. Persiste el mensaje del almacén de certificados de Windows. El nuevo `prueba_dedos_meshy.gd` verifica deformaciones localizadas reales, cierre/liberación por objeto, ancho de palma sobre mango, independencia de copias y agarre/dirección/impacto único de ambos cortes nativos. Los controles de la auditoría inferior se conservan como antecedentes.

Pendiente visual observado y separado del cierre: el extremo del hacha puede atravesar el suelo al terminar el descenso de su clip original. No se cambió esa trayectoria para ocultar el problema; requiere ajustar la presentación del corte y su altura/contacto. Los controles de dedos no certifican esa trayectoria como terminada.

## Bárbaro con reposo bajo · corrección posterior del 15/12/2026

La captura del creador mostró que el reposo seguía pareciendo una guardia alta. El reposo generado copiaba las rotaciones de clavícula de la pose de enlace T; además los objetivos PESADA mantenían manos/codos altos y separaban las manos del mandoble unos 30 cm, llevando el apoyo hacia la guarda. No era necesario regenerar el modelo.

Se relajan las clavículas 10° en la animación neutral generada, sin editar huesos de enlace, GLB ni clips fuente. El Bárbaro usa objetivos de reposo propios a la altura de la cintura y un polo de codo bajo; mano izquierda con orientación opuesta sobre el mango. Separaciones editables de 18 cm para mandoble y 26 cm para hacha en reposo. Marcha pesada con elevación de sólo 2 cm y apoyo de 18 cm; guardia, cortes nativos y momentos de impacto conservados. El polo bajo se desactiva en aire/nado y se mezcla al cambiar de estado.

Parámetros en `PerfilAnimacionesMeshy`: `descenso_hombros_reposo`, `mano_pesada_reposo`, `eje_pesada_reposo`, separaciones, `polo_pesada_reposo` y `elevacion_portado_pesada`. La relajación de clavículas pertenece al reposo neutral compartido; los objetivos y el polo nuevos sólo al mandoble/hacha del actor Meshy. El Muro y las figuras anteriores conservan sus agarres específicos.

Banco gráfico del mandoble/hacha inspeccionado desde frente, lado y espalda, incluyendo marcha, con el permiso gráfico del chequeo en curso. Capturas en `Codex/Revisiones/Barbaro_Reposo_20261215/`; muestra vigente del mandoble en `MandobleFinal/`. Verificación final: 106 + 141 controles aprobados, sin errores de script observados; aviso del almacén de certificados de Windows documentado. Las nuevas comprobaciones exigen hombros más bajos que en T, codos/manos bajos, palmas sobre el mango y debajo de la guarda, y orientaciones de mano opuestas. Se conservan contacto en carrera, saltos/nado y un impacto/retorno de los cortes. No se añaden articulaciones de dedos: su cierre alrededor del mango sigue pendiente del rig.

## Revisión gráfica autorizada · 15/12/2026

Con permiso expreso del creador se inspeccionó el modelo/equipo real en un banco gráfico aislado. Las poses procedurales ahora aproximan ambos agarres al cuerpo antes del IK: la muestra de estocada pasó de extensión 1,482 a 1,071 aprox. sin soltar el arma. Escudo/arco verticales al caminar; maza/hojas hacia abajo, vara/látigo hacia arriba; asta inclinada hacia fuera de la cresta. Ejes y margen anatómico (1,08) editables en `PerfilAnimacionesMeshy`. 106 + 127 controles finales aprobados, sin errores de script observados; aviso de certificados del anfitrión. [Informe, capturas y límites](AUDITORIA_PROTAGONISTA_20261215.md). No cambian mallas, física o reglas. Dedos, clips específicos y pies en desniveles siguen pendientes; no extrapolar el permiso a ventanas futuras.

## Auditoría de contacto real · 15/12/2026

Se detectó y corrigió deriva de los nodos auxiliares de palma al correr: la prueba anterior seguía el proxy, pero la empuñadura física podía quedar separada. Se restablece su montaje neutral antes de cada pose y se conserva al reequipar. Nueva regresión mide objetos reales durante carrera girada, aire, parada y cambio de equipo; también se corrige acercamiento de Pícaro/Domador. 245 controles breves aprobados entre cuatro verificaciones, sin ventanas/perfil habitual ni errores de script observados; aviso de certificados del entorno documentado. [Informe rector y pendientes](AUDITORIA_PROTAGONISTA_20261215.md). No se modificaron cuerpo, prendas, clips fuente ni estadísticas. El creador preparará los modelos futuros; no se solicitó generación Meshy.

## Agarre y marcha actualizados · 15/12/2026

El escudo usa la orientación específica de la mano izquierda importada. Se añadió maneral real en el punto de contacto; el equipo acompaña los brazos del clip al caminar, con apoyo ajustado para armas de dos manos. Parámetros visuales en `PerfilAnimacionesMeshy`, desactivables. 106 controles sin fallos y sin ventanas/debugger; valoración visual pendiente. Detalle y presupuesto de futuras armas, todavía sin generar: [ARMAS_MESHY_PLAN.md](ARMAS_MESHY_PLAN.md).

## Equipo actualizado · 15/12/2026

Las cuatro prendas simples de abajo se conservan como respaldo, pero el juego usa ahora las apariencias detalladas generadas y adaptadas en [EQUIPO_MESHY.md](EQUIPO_MESHY.md). Catálogo editable, texturas 2K y mismas recompensas/estadísticas. Límite visual de extensión de brazos ajustado a 1,5 para mantener contacto en estocadas bajas después de asentarse el reposo; altura del montaje conservada. Verificación ampliada a 60 controles aprobados sin ventanas y en revisión gráfica breve autorizada. Los límites de dedos y clips pendientes continúan vigentes.

## Integración vigente · 14/12/2026
El creador autorizó importar el paquete y abrir el debugger si hacía falta. El nuevo protagonista está activo mediante `jugador/modelos/portavoz_klaimyr.tscn`, que ahora usa `portavoz_meshy.tscn`. La escena y el GLB anteriores se conservan. No se cambian escenas grandes, project.godot, estadísticas, física, cámara, progreso, clases o formato de guardado.

### Recursos y animación
- `personajes/modelos/klaimyr/meshy/guardian.glb`: cuerpo original, con sus colores/UV y animaciones. Material PBR con color y normales originales a 4K; metallic/roughness se empaquetan juntos al convertir.
- Huesos renombrados a español con correspondencia registrada; una raíz y seis segmentos de cola añadidos: 35 huesos finales. La cola conserva su geometría corta; sólo se ajustaron pesos de esa región. Exportación con hasta cuatro influencias por vértice.
- Doce clips originales preservados. Importación a 60 FPS (`guardian.glb.import`). Marcha/carrera seleccionadas por el estado real del controlador, con ritmo y mezcla editables. El avance horizontal neto se neutraliza en el espacio del esqueleto, incluso cuando la raíz tiene ejes rotados.
- El paquete no tiene un reposo neutral. Se genera una animación provisional con el reposo del rig, ambos pies en el suelo y respiración suave. No se usa permanentemente la guardia de hacha para todas las clases.
- Hacha usa `Attack` como corte descendente; mandoble usa `Charged_Slash`. Duración/instante de contacto editables. El arma sigue la mano del clip y se ajusta la segunda mano; el callback de impacto mecánico sigue ejecutándose una sola vez.
- `Dead` está disponible para la caída del protagonista. No se asignan indiscriminadamente los otros siete clips: guardias/giro de hacha, marcha agachada, corte ascendente, doble hoja y secuencia de arco quedan conservados para adaptaciones específicas.
- Lanza/tridente, maza/escudo, cetro/escudo, dos hojas, látigo y arco mantienen sus presentaciones existentes y el ajuste de brazos al equipo. Salto y natación conservan la mecánica y una presentación procedural provisional donde falta clip.
- Bibliotecas de animación y rig independientes por copia: el inventario o la arena no cambian la pose del personaje de exploración.

### Equipo visible
Cuatro apariencias originales de prueba en `objetos/modelos/armaduras/meshy/`: torso con protección de hombros, arnés abierto de cabeza, brazales y protección de cola. Se construyen sobre la superficie y pesos del nuevo cuerpo mediante `herramientas/blender/equipo_meshy.py`; el traslado directo de prendas del rig anterior no daba un ajuste correcto y no se usa en la entrega.

Se conservan los mismos objetos, ranuras, propiedad, fuentes de recompensa y aportes a Defensa. `EquipoVisibleMeshy` elige la apariencia adecuada sin duplicar inventario. El modelo no introduce colisiones nuevas; cápsula de juego comprobada: radio 0,3 y altura 1,5.

### Ajustes para continuar
- `jugador/modelos/animaciones_meshy.tres` / `PerfilAnimacionesMeshy`: clips, mezclas, velocidades de referencia, respiración, duración/contacto de cortes, separación de palmas y amplitud de cola.
- `portavoz_meshy.tscn`: altura del montaje de armas, centro de agarre, separación del torso y límite de extensión de brazos. Son parámetros visuales, no daño/alcance.
- `herramientas/blender/preparar_portavoz_meshy.py`: conversión reproducible desde el ZIP/FBX del creador o una copia .blend. Acepta `--fuente=...`, `--trabajo=...` y `--destino=...`. No instala paquetes ni descarga contenido. Las medidas de prendas/cola en los generadores están expresadas en metros sobre el modelo de 1,9 m de alto; son medidas de ajuste provisional, no reglas de raza.
- Para volver al modelo anterior: cambiar la referencia compartida en `portavoz_klaimyr.tscn` a `portavoz_jugable.tscn`.

### Verificación y límites
`herramientas/prueba_portavoz_meshy.gd`: 53 controles aprobados. Modelo principal, doce clips/reposo, material, cápsula, cuatro prendas y dimensiones de torso, marcha/carrera sin avance duplicado, diez combinaciones de armas y sus poses relevantes (incluidas estocadas profundas y alzado), ocultación/reaparición en nado, impacto único y retorno de ambos cortes, copias independientes, retrato de inventario congelado y arena principal. Tolerancia de contacto de palmas: 1,5 cm; altura del montaje recalibrada a 1,18 m, sin mover el esqueleto/cápsula. Procedencia y hashes de la integración en `arte_fuente/meshy_guardian_20261214/integracion.json`.

Prueba sin ventanas y revisión visual breve en escena aislada con OpenGL Compatibility; no recorrido completo del Acto 1 o de cada combinación de habilidades. Capturas y registros en `Codex/Revisiones/Meshy_20261214/`; capturas finales de reposo en `ReposoFinal` y de armas/cortes en `CapturasFinal`. Los ensayos se cerraron al terminar, con audio Dummy y APPDATA/LOCALAPPDATA dirigidos a un perfil temporal. Ninguna partida habitual se leyó/modificó. Los registros incluyen un aviso del host sobre el almacén de certificados de Windows; no hay errores de scripts/materiales del proyecto en las ejecuciones finales.

**Pendiente real:** el rig del paquete no trae dedos independientes. El contacto de las palmas está ajustado, pero cerrar cada dedo alrededor del mango requiere rig adicional. También faltan clips propios de salto/nado/defensa/reacción/estocadas y adaptación específica de los clips de arco/doble hoja. Las cuatro prendas nuevas son apariencias originales provisionales; sus diseños se pueden refinar. El ZIP y las referencias originales quedan intactos; sin push remoto.

## Auditoría inicial (antecedente)

## Decisión del creador
Usar el modelo incluido como nuevo protagonista, no limitarse a retargetear sus animaciones al modelo anterior. Confirmación recibida durante la revisión del paquete. Esta decisión sustituye el modelo visual, sin modificar raza, clase, estadísticas, cámara, colisiones, progresión o reglas de combate.

## Paquete inspeccionado
Original intacto: `C:/Users/Emi/Desktop/Emblema/Meshy_AI_Emberclaw_Guardian_20261214_animated_mixamo_60fps_All_animation.zip`.
La ruta facilitada corresponde a este ZIP, no a una carpeta existente.

Inspección estática del FBX binario mediante biblioteca estándar de Python, sin Blender/Godot, ventanas, render, importaciones del motor o partida guardada. Resultado reproducible y herramienta en `arte_fuente/meshy_guardian_20261214/`, excluidos de importación por el .gdignore de arte_fuente. No se evaluó visualmente la deformación, el estilo del ataque ni la calidad del agarre.

- FBX 7400 con un modelo de malla, un material y 28 nodos LimbNode.
- 9.918 vértices y 9.920 polígonos según la estructura FBX. No confundir polígonos con triángulos.
- Cuatro mapas PNG de 4096 × 4096: color, normal, metallic y roughness.
- 12 AnimationStack; sus 3.132 curvas presentan muestreo inicial de 60 FPS, coincidente con la configuración global del archivo.
- Armature y objeto de malla incluyen rotación de -90° en X y escala 100. Normalizar al importar y medir la altura antes de elegir la escala del contenedor; no copiar estos valores al jugador ni modificar su cápsula.
- Esqueleto humanoide Mixamo con manos/pies y nodos terminales. No hay cadena de huesos de cola ni articulación completa independiente de dedos.

## Clips y asignación inicial propuesta
Los destinos son candidatos por el nombre del clip, no validación visual de su contenido. No reutilizar cortes como estocadas.

| Clip FBX | Duración | Uso candidato |
| --- | ---: | --- |
| Running | 0,633 s | Carrera de exploración |
| Walking | 1,033 s | Marcha de exploración |
| Attack | 2,800 s | Ataque pendiente de identificar visualmente |
| Axe_Breathe_and_Look_Around | 11,267 s | Reposo armado con hacha |
| Axe_Spin_Attack | 2,500 s | Giro de hacha, sin cambiar efectos del combate |
| Axe_Stance | 6,100 s | Entrada a guardia de hacha; no asumir bucle |
| Cautious_Crouch_Walk_Forward | 1,133 s | Marcha agachada, con compensación de desplazamiento |
| Charged_Slash | 2,200 s | Corte cargado, confirmar arma y empuñadura |
| Charged_Upward_Slash | 3,167 s | Corte ascendente, confirmar arma y empuñadura |
| Dead | 2,967 s | Derrota/muerte visual; no repetir |
| Double_Blade_Spin | 5,667 s | Giro de dos hojas; no asignar a lanza |
| Draw_and_Shoot_from_Back | 7,833 s | Preparación/disparo de arco; revisar división de fases |

La traslación local inicial y final de Hips prácticamente coincide en Running y Walking. Hay desplazamientos netos en otros clips, especialmente marcha agachada, Axe_Stance y Double_Blade_Spin; neutralizarlos donde el controlador de juego deba conservar el desplazamiento. Estas medidas son del espacio local FBX, no metros del juego. No usar todos los clips como bucles ni inferir continuidad de rotación solamente por las posiciones de Hips.

## Adaptación requerida sobre el juego
El modelo actual usa `jugador/modelos/portavoz_jugable.tscn` y `FiguraPortavoz`. Sus huesos españoles, el reinicio de poses por código y las mallas de armadura dependen del esqueleto anterior. No basta con sustituir el GLB por este FBX.

1. Importar solo este paquete en un proyecto temporal mínimo, sin autoloads o escenas del juego; verificar recursos/nodos/animaciones/transformaciones, sin dibujar ni abrir ventanas. Las cuatro texturas 4K hacen que esta operación pueda consumir CPU y memoria; requiere consultar antes al creador.
2. Preparar un adaptador visual que conserve el contrato FiguraKlaimyr/FiguraPortavoz para exploración, arena y copia del inventario. El AnimationPlayer será dueño de los huesos animados; el código anterior no debe sobrescribirlos cada cuadro.
3. Ajustar marcha/carrera y transiciones según velocidad real sin tocar la física/cámara. Conservar el control del movimiento en Jugador; no sumar el avance del clip a la física.
4. Reubicar armas separadas en las manos; mantener los efectos/tiempos de impacto existentes. Reajustar la segunda mano cuando corresponda. Los clips no definen estadísticas, turnos o daño.
5. Adaptar equipo visible a las nuevas proporciones y rig: la Skin del equipo anterior no es directamente compatible. Preservar ranuras, inventario y bonificaciones; no esconder el fallo de montaje ni dar por ajustadas las piezas sin revisarlas.
6. Cola y dedos: revisar los pesos actuales al importar. El paquete no contiene huesos dedicados de cola; para una cola flexible hará falta una cadena adicional y pesos. No prometer flexibilidad por el mero cambio de malla.
7. Saltar/nadar/reacción al daño/defensa/reposo neutral/estocadas no cuentan con clips independientes identificados. Mantener un recurso visual provisional explícito cuando falte animación; no desactivar esas acciones jugables ni sustituirlas por un ataque inadecuado.
8. Cuando el adaptador y el recurso estén verificados, activar el nuevo protagonista a través de la escena compartida por exploración/combate/inventario, conservando el modelo anterior para volver atrás.

## Estado de la auditoría inicial (histórico)
Al terminar la auditoría estática, la importación y el reemplazo estaban pendientes de autorización. El creador los autorizó después; el estado vigente es la integración documentada al comienzo de este archivo. El ZIP original permanece intacto; sin publicación remota.


## Lote de armas y protección ampliada · 15/12/2026

**Armas Meshy y recorridos · 15/12/2026:** generado e integrado el lote aprobado de once piezas T3 + Meshy 7 PBR 2K: 231 créditos exactos, saldo 1091 → 860. Catálogo compartido por exploración, combate e inventario; escudo/daga reutilizados, cuerda/flecha/correa conservadas. Montaje en metros y materiales adaptados. Separación visual de cuerpo/apoyo, recuperación del mandoble y orden de procesamiento corregidos; dedos/agarres/reglas preservados. [Guía, ajustes, procedencia y límites](objetos/modelos/armas/LEEME.md). Perfil temporal y revisión gráfica autorizada; no se abrió la partida habitual ni se publicó en GitHub. Esta autorización de producción sustituye la pausa histórica del lote.

El cuerpo GLB, sus UV/texturas y los clips originales siguen intactos. La protección parte de secciones de las mallas de equipo visibles y envolventes del cuerpo animado; aproxima ambos agarres sin deformar el mango y abre las poses que lo requieren. Hacha mantiene su rumbo corregido; mandoble comparte control de apoyo y regreso desde la pose visible. Hay una única secuencia de pose/protección/IK: el arma no sobrescribe el ajuste de la figura en un procesamiento posterior. Las piezas secundarias conservan independencia. La comprobación del apoyo vuelve a verificar cuerpo y alcance; no vuelve a imponer un rumbo que atraviese el torso. Parámetros en PerfilAnimacionesMeshy. Detalles, originales/IDs y tamaños en la guía enlazada.
