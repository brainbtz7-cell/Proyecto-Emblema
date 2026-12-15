# Revisión visual de brazos, látigo y Whiskerwolf · 15/12/2026

Estado vigente posterior a `REPOSO_Y_LATIGO_20261215.md` y a la primera integración del compañero. El creador autorizó expresamente esta ejecución gráfica. Reiniciar el juego para cargar los ajustes; no hace falta comenzar otra partida.

## Cambios incorporados

- Brazos bajos en reposo y marcha, manteniendo los agarres y el cierre de dedos. En armas largas y pesadas se adelantó el portado para que el mango no quede detrás del torso; hacha/mandoble se inclinan hacia fuera y más abajo para despejar el rostro. Los ataques conservan sus poses de combate, en lugar de forzarlos a mantener los brazos bajos durante el golpe.
- La correa comienza con cuatro tramos de arco circular tangente al extremo del mango. La parte libre conserva gravedad, inercia y restricciones de longitud; durante el latigazo la curva se abre gradualmente. Una malla tubular continua reemplaza la apariencia de cilindros unidos, evitando el quiebre visual junto a la empuñadura. Mango y agarre Meshy conservados.
- El paquete recibido no contiene una animación de reposo. Se genera `Reposo_Whiskerwolf`, provisional y editable, con cuatro apoyos, respiración leve y movimiento discreto de cabeza/cola. No congela un fotograma de caminar.
- Se elimina la elevación constante de 9 cm. Después de evaluar la pose se muestrea una selección de la piel deformada de las patas y se ajusta externamente la altura visual sobre el terreno, con margen de 3 mm, sólo en reposo/caminar. No se bajan todas las patas a la vez: las que están en fase de paso deben elevarse. Carrera y ataques conservan sus fases aéreas.
- Seguimiento con aceleración y desaceleración gradual según el recorrido pendiente. La animación utiliza la velocidad realmente desplazada. Al reunirse intenta un lugar lateral con suelo y acceso libres para evitar aparecer entre las piernas del protagonista.
- Los seis clips, GLB, texturas y pesos recibidos permanecen intactos. Caminar mantiene sus curvas y velocidad de reproducción original; nadar conserva su hundimiento y queda fuera del ajuste de apoyo.

## Parámetros y archivos

`efectos/latigo_del_domador.gd`: tramos/ángulo del arco, longitud, gravedad y amortiguación. `jugador/perfil_animaciones_meshy.gd`: ejes de portado y avance del mango. `jugador/figura_portavoz_meshy.gd`: aplicación del portado.

`fauna/companeros/figura_whiskerwolf.gd`: reposo generado, amplitudes, período, margen de apoyo y umbral de carrera. `apoyo_visual_whiskerwolf.gd`: muestreo ligero de piel, preparado una sola vez. `acompanante_del_domador.gd`: velocidad, respuesta, aceleración y lugar lateral de reunión. Son ajustes técnicos provisionales, no cambios al kit, cacerías, daño o progresión.

## Comprobación realizada

Banco gráfico aislado en Godot 4.7.2, con jugador, equipo y controlador reales, perfil temporal y sin cargar la partida habitual. Revisados reposo/marcha de diez combinaciones, salida del mango de cerca, ataque/recuperación del látigo, estocadas y cortes pesados. Del compañero se revisaron reposo animado, seguimiento caminando, Acoso/regreso y nado. Se inspeccionó el video completo por muestras y secuencias más densas de látigo y caminata.

Video de 38,8 segundos, 1280 × 720 a 30 FPS: `Codex/Entregas/Revision_Domador_Whiskerwolf_20261215.mp4`, junto al proyecto. Capturas y registros: `Codex/Revisiones/Visual_Domador_Whiskerwolf_20261215/Final`. La pata de apoyo quedó entre 2,99995 y 3,00005 mm sobre el plano en 112 muestras después de dibujar la pose. No se observó flotación persistente durante esa caminata.

**329 controles aprobados:** 41 de integración del compañero, 86 de reposo/correa, 141 de presentación de clases y 61 de dedos. Pruebas en `herramientas/prueba_whiskerwolf_integrado.gd`, `prueba_reposo_y_latigo.gd`, `prueba_presentacion_clases_meshy.gd` y `prueba_dedos_meshy.gd`. Banco visual reproducible: `herramientas/revision_visual_domador_y_companero.gd`; requiere nueva autorización para futuras ejecuciones gráficas.

Sin errores de script/materiales observados. Persiste el aviso del almacén de certificados de Windows. La captura con audio ficticio informó cuatro objetos de audio pendientes al cerrar (dos `AudioStreamWAV` y dos `AudioStreamPlaybackWAV`); no se atribuyen a las mallas ni se presenta el registro como libre de avisos.

Alcance: revisión sobre un plano y con objetivos de prueba; no recorrido completo del Acto ni garantía de contacto en cada desnivel/decorado. Las colisiones de correa siguen siendo una aproximación del cuerpo y suelo. Sin importaciones, créditos Meshy, cambios de guardado, publicación remota ni procesos gráficos de revisión abiertos al terminar.
