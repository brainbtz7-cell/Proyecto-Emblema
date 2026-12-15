# Brazos bajos y correa del Domador · 15/12/2026

**Revisión visual de Domador y Whiskerwolf · 15/12/2026:** salida circular continua del látigo y recuperación; portado largo adelantado y bajo; compañero con reposo animado, apoyo dinámico y seguimiento gradual. Caminar/nado fuente conservados. 329 controles aprobados y revisión gráfica expresamente autorizada, en perfil aislado; video de 38,8 s incluido. [Cambios, parámetros y límites](REVISION_DOMADOR_WHISKERWOLF_20261215.md). Sustituye la elevación fija de 9 cm y el reposo congelado de la integración inicial. Reiniciar sin nueva partida; sin cambios de reglas, modelos o créditos.

La captura del creador mostró al Domador parado con los codos a la altura de los hombros. El reposo generado copiaba las rotaciones de enlace T, salvo 10° de clavícula. Además, el portado relajado sólo se activaba al moverse y al detenerse recuperaba los objetivos altos del arma. La correa era una curva local fija: al girar el mango giraba también su caída y su longitud variaba artificialmente con tensión.

## Pose y equipo

El reposo generado ahora orienta húmeros y antebrazos hacia abajo, con flexión leve. No cambia el esqueleto de enlace, las mallas, las texturas ni los clips importados. Las figuras sin arma conservan los brazos de esa pose en tierra.

El equipo sigue las manos bajas también en reposo. El primer fotograma y los retratos congelados reciben la pose final, sin comenzar con los objetivos altos. El Bárbaro conserva sus agarres bajos de dos manos; lanza/tridente se portan cruzados a la altura de la cintura, con separación propia. En marcha, los objetivos de palma mezclan el balanceo del clip con la referencia baja y un polo de codo inferior. Los pasos y las piernas no se modifican.

El portado sólo se aplica en la postura base del arma. Guardias, posturas activas y ataques mantienen sus objetivos de combate. Al preparar una acción se capturan los agarres visibles antes de interpolar, para que el movimiento comience desde las manos bajas; salir del ataque vuelve al reposo bajo. No se cambian efectos, tiradas, daño ni tiempos de impacto. Nado y clips nativos de corte quedan fuera de esta relajación.

Parámetros en `jugador/perfil_animaciones_meshy.gd`, recurso `jugador/modelos/animaciones_meshy.tres`: direcciones de brazo/antebrazo, relajación de marcha, portado en reposo, ejes y separación de astas. Implementación en `jugador/figura_portavoz_meshy.gd`. `efectos/arma_del_guerrero.gd` reutiliza la captura de agarres al preparar y recuperar acciones.

## Látigo

Se conserva el mango Meshy y el agarre que ya funcionaban. La salida de la correa coincide con su extremo superior local Y = 0,16 m. Sus dieciséis tramos utilizan puntos en espacio mundial con gravedad, amortiguación y restricciones de distancia. La mano mueve el anclaje y los demás puntos acompañan con inercia; girar el mango no gira la gravedad.

La tensión existente guía el latigazo hacia el frente del personaje, con una onda suave. Al liberarla vuelve a caer y oscilar; no se interpola entre dos curvas de distinta longitud. La longitud provisional es 1,8 m, editable junto con gravedad, amortiguación, respuesta y anclaje en `efectos/latigo_del_domador.gd`.

Los puntos respetan una altura de apoyo consultada debajo de la mano, evitando tomar un techo como suelo, y una envolvente sencilla del cuerpo. No hay colisiones jugables nuevas ni simulación de daño en la correa. Los saltos grandes de posición restablecen sus puntos para no dejarla estirada entre escenarios; las copias mantienen estado independiente. La simulación se omite si el arma está oculta. La envolvente es aproximada: no representa cada detalle de armadura ni todo el decorado posible.

## Validación y alcance

**285 controles aprobados sin ventanas:** 83 de reposo/correa, 141 de presentación de clases y 61 de dedos/cortes. Perfil temporal; sin importar modelos, sin renders y sin abrir partida habitual o debugger. Aviso conocido de certificados de Windows; sin errores de script/materiales/UID observados en los registros finales.

El nuevo ensayo mide directamente ambos húmeros: menos de 45° respecto de la vertical descendente en reposo y menos de 55° en las muestras de marcha para diez combinaciones. Antes, el Domador mostraba aproximadamente 101° y 93° en reposo. Después queda aproximadamente en 10° y 28°, conservando las palmas sobre el mango. Incluye primera pose, retorno de guardia, marcha, preparación desde la posición visible, apoyo bajo techo, despliegue, recuperación y teletransporte de correa. El ensayo anterior que exigía portado cero al parar se actualizó para exigir el nuevo estado bajo; las pruebas de agarre físico y alcance anatómico permanecen.

Pruebas: `herramientas/prueba_reposo_y_latigo.gd`, `herramientas/prueba_presentacion_clases_meshy.gd`, `herramientas/prueba_dedos_meshy.gd`. Registros locales: `Codex/Revisiones/Reposo_y_Latigo_20261215`, junto al proyecto. Resumen versionado: `arte_fuente/meshy_guardian_20261214/reposo_y_latigo_20261215.json`.

No hubo revisión gráfica nueva ni recorrido completo del Acto. Reiniciar el juego para recrear el reposo generado y la correa; una partida nueva no es necesaria. La integración y los clips del Whiskerwolf permanecen intactos.
