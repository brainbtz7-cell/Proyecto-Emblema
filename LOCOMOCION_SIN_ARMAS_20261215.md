# Locomoción sin armas · 15/12/2026

## Cambios incorporados

La revisión acotada encontró alternancia de clips al oscilar alrededor de los umbrales: 23 cambios en 24 cuadros cerca de carrera y 24 cerca de reposo. Las dos fronteras usaban un único valor de entrada/salida, así que cualquier variación mínima reiniciaba la mezcla. La nueva selección de manos libres usa umbrales separados: inicia marcha a 0,18 m/s y vuelve a reposo por debajo de 0,06 m/s; carrera entra al superar 0,30 del impulso de carrera y sale por debajo de 0,12. Son ajustes técnicos provisionales editables, no cambios de velocidad ni reglas de clase.

Marcha/carrera conservan la fracción del paso al cambiar de clip. Un desfase editable permite ajustar futuros clips con otro orden de apoyos. Se suaviza el ritmo del clip en 0,10 s, sin suavizar los controles físicos. La mezcla usa segundos reales (0,20 s en marcha/carrera; 0,28 s al detenerse), con velocidad propia por animación, en lugar de acelerar o frenar también el reloj de la transición. Mientras dura una mezcla se conserva el ritmo con que comenzó: repetir `play` durante ese intervalo cancela los clips que aún estaban saliendo y produjo saltos en el ensayo; esa repetición se evita. Una vez completada se actualiza el ritmo sin reiniciar la posición.

El controlador entrega a la figura el desplazamiento real de `move_and_slide`, no la velocidad solicitada contra un obstáculo. La prueba con pared confirmó reposo mientras se mantiene pulsado avanzar y la colisión impide desplazarse. El giro corporal ya tenía interpolación; se conserva y se comprobó que no salta instantáneamente un cuarto de vuelta.

## Anatomía y alcance

Las curvas de hombros, codos y muñecas siguen siendo las del reposo generado y los clips del creador. Sin arma no se ejecuta IK de agarre: las manos permanecen libres. No se cambian longitudes de brazo/antebrazo, malla, pose de enlace, pesos, piel o texturas. No se imponen grados humanos genéricos sobre ejes locales arbitrarios. [Criterios anatómicos y referencias](REFERENCIAS_DE_MOVIMIENTO_Y_ARMAS_GUARDADAS.md).

El nuevo tratamiento sólo se aplica a locomoción en tierra sin armas en manos. La presentación de nado/aire y las acciones forzadas conservan su ruta anterior. Al equipar un arma se restablece el reloj anterior para no heredar la velocidad personalizada de marcha. Combate, agarres, daño, impactos y progresión permanecen fuera de este ajuste. La natación real del compañero Whiskerwolf tampoco se modifica.

## Validación

**56 controles aprobados sin ventanas:** 19 de locomoción y 37 de armas guardadas. Perfil temporal, audio silenciado, sin abrir partida habitual, debugger, editor, render, importaciones o simulaciones de balance. No se observaron errores de script en los registros finales; persiste el aviso conocido del almacén de certificados de Windows.

La secuencia de auditoría pasó de 23/24 alternancias de carrera/reposo a cero. En esa secuencia de entradas, el máximo giro local por cuadro durante el frenado pasó de 34,59° a 10,20° a 60 muestras/s; el nuevo ensayo específico de frenado midió 5,47° por cuadro en otra fase del ciclo. Son mediciones de secuencias concretas, no límites universales ni certificación anatómica. Running conserva su elevación de brazos original; su naturalidad aún debe juzgarse visualmente.

Herramientas: `herramientas/auditar_locomocion_sin_armas.gd`, `prueba_locomocion_sin_armas.gd` y `prueba_armas_guardadas.gd`. Informe: `arte_fuente/meshy_guardian_20261214/locomocion_sin_armas_20261215.json`. Parámetros: `jugador/perfil_animaciones_meshy.gd`; implementación: `jugador/figura_portavoz_meshy.gd` y alimentación de velocidad en `jugador/jugador.gd`.

## Revisión visual completada con autorización

El creador autorizó expresamente la comprobación en el turno siguiente. Se ejecutó Godot 4.7.2 en una escena aislada con el jugador/controlador reales, equipo completo, armas ocultas y perfil temporal. Entradas de caminar, correr, parar y cambiar de dirección; cámaras frontal de tres cuartos, perfil y espalda. Se grabaron 689 cuadros a 30 FPS (22,97 segundos) y diez capturas, sin sonido. Se inspeccionó una distribución de imágenes a lo largo de todo el video y secuencias más densas de cambio marcha/carrera, frenado, giro y brazos de perfil durante la carrera.

En esas muestras no se observó retorno a pose T, inversión repentina del codo o giro brusco de muñeca. El reposo deja los brazos a los costados; la carrera los eleva como parte del balanceo del clip, sin mantenerlos extendidos lateralmente. El frenado recupera el reposo sin alternar clips. No se hizo una nueva corrección de anatomía basándose sólo en los números: el movimiento fuente se conserva. Las manos de Running siguen bastante abiertas y el reposo generado es discreto; quedan como refinados para próximos clips.

La comprobación contra pared terminó con velocidad real `(0,0,0)` y `Reposo_neutro` mientras se sostenía la entrada. En la toma final la pared tapa el cuerpo desde la cámara frontal: esa conclusión se apoya en el registro/controlador y los controles anteriores, no en una inspección visual de las manos detrás del obstáculo.

Video: `Codex/Entregas/Revision_Locomocion_Sin_Armas_20261215.mp4`, junto al proyecto. Capturas: `Codex/Revisiones/Locomocion_Visual_20261215/Capturas`. Herramienta: `herramientas/revision_visual_locomocion_sin_armas.gd`. Informe versionado: `arte_fuente/meshy_guardian_20261214/revision_visual_locomocion_20261215.json`.

No se observaron errores de script durante la ejecución. Avisos del entorno: certificados de Windows y espacio libre bajo para grabación (7,16 GiB); el archivo se completó. El punteado/aliasing de las líneas del suelo pertenece al banco de prueba y no se modificó el escenario del juego para esta revisión. Partida habitual intacta; Godot de prueba y conversión de video terminados. Sin nuevas pruebas de balance o importaciones, sin cambios a clips, combate o modelos en este pase visual.

Límite: escenario plano, no recorrido completo del Acto ni verificación de todos los desniveles, sombras o encuentros. Nuevos clips de descanso pendientes del creador; futuras ejecuciones gráficas siguen requiriendo consulta previa. Reiniciar el juego; no requiere partida nueva.

Referencia de API consultada para velocidad personalizada, avance y mezclas: [Godot · AnimationPlayer](https://docs.godotengine.org/en/stable/classes/class_animationplayer.html).
