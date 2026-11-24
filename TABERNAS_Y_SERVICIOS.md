# Tabernas transitables · Junco y Albor

Pedido del creador: reconocer servicios por el edificio y descansar dentro de una taberna atendida. Decisión explícita posterior: usar provisionalmente la **tabernera albatros en ambos pueblos**. La cabra de Riscabruna queda reservada para ese pueblo; no se inventó un diseño específico de Albor.

Se convirtieron dos casas existentes, conservando sus plantas y alturas: Junco en (69, 39), de 7,7 × 5,3 m; Albor en (80, −150), de 6,8 × 5 m. La puerta de Albor se orientó hacia la calle mediante media vuelta, conservando la misma huella rectangular. Los demás edificios mantienen su distribución. Los bancos exteriores de descanso ya no se instancian en Salbruma.

Ambas tabernas tienen el mismo cartel con **jarra y cama**, toldillo terracota y luz de acogida. Junco conserva su cubierta rojiza sencilla; Albor mantiene su acabado local y cubierta oscura. Son propuestas de arquitectura del prototipo, no nombres propios, emblemas culturales ni arte final. No se añadieron assets externos, especies, recompensas, tienda o economía.

## Usar y editar

Abrir el acceso habitual **Jugar_Proyecto_Emblema.cmd** y elegir **Continuar**. En Junco, buscar la casa verde de la calle sur, con el cartel de taberna. Se entra **caminando por la puerta**, sin carga ni teletransporte. Acercarse al mostrador y pulsar **E → Descansar**. Para salir, caminar por la misma puerta. Albor ofrece el mismo servicio y conserva el requisito de las siete entregas de Junco.

El techo y la fachada completos se ocultan al entrar; paredes bajas permiten leer la sala. Las paredes físicas siguen activas, con una abertura real y rampa con rellano. La cámara conserva su orientación horizontal y controles; adopta una inclinación interior de −55° y distancia 7,8 m, sin que el brazo choque con las paredes ocultas. Al salir recupera la inclinación, distancia elegida y colisiones de exterior. El giro horizontal sigue libre dentro; inclinación y zoom se fijan durante la visita para leer la sala.

El servicio **hereda PuntoDeDescanso**: confirmación, curación completa gratuita provisional y reposición de fauna/enemigos comunes al descansar. Cancelar no cura ni repone. Las bajas únicas de encargos conservan sus reglas anteriores. La interacción está deshabilitada fuera del edificio y además comprueba la posición real al solicitar descanso. Los nombres de los nodos DescansoJunco/DescansoAlbor se mantienen para compatibilidad.

La posición segura interior usa el guardado existente; Continuar reconstruye el techo oculto y el encuadre al detectar al jugador dentro. No cambia el formato ni se borra el progreso. Las pruebas usan un archivo aparte en `.godot`; la partida personal no se modifica.

| Archivo | Función |
| --- | --- |
| `mundo/edificios/taberna_costera.tscn` | Prefab compartido y zona de atención; modelo y posición de la tabernera configurables. |
| `mundo/edificios/taberna_costera.gd` | Planta, altura, colores, nombre, entrada física y activación de vista interior. |
| `mundo/edificios/identidad_taberna.tres` | Identidad común editable: colores del cartel/pictograma/toldillo, acceso, pared recortada y cámara. |
| `mundo/edificios/identidad_taberna.gd` | Campos exportados del recurso compartido. |
| `mundo/edificios/interior_de_taberna.gd` | Constructor original de sala, mobiliario, cartel y colisiones. |
| `mundo/punto_de_descanso.gd` | Lógica anterior reutilizada, con punto de atención y posición del habitante configurables. |
| `mundo/casa_costera.gd` | Variante de fachada abierta; receta compartida para muro visible y físico. Las casas cerradas conservan el comportamiento anterior. |
| `mundo/salbruma/salbruma.tscn` | Dos instancias de taberna; exclusiones de pasto por sus huellas. |
| `mundo/salbruma/elementos_de_salbruma.gd` | Omite las dos casas cerradas reemplazadas, evitando geometría/colisiones superpuestas. |
| `mundo/salbruma/pasto_de_salbruma.gd` | Despeja las huellas de edificios configurados, conservando las muestras aleatorias exteriores. |
| `jugador/camara_orbital.gd` | Encuadre interior con restauración del exterior y sin invertir la dirección de movimiento. |
| `interfaz/rotulos_de_personajes.gd` | Punto de rótulo opcional para alinear el nombre con la tabernera interior. |
| `herramientas/prueba_tabernas.gd` | Recorrido real por puertas, colisiones, interacción y continuación dentro. |

En el editor, seleccionar **DescansoJunco** o **DescansoAlbor** para recolocar el edificio completo y editar planta/colores/modelo. Ambos instancian el mismo prefab; la geometría se organiza al ejecutar en **Exterior**, **EstructuraFisica**, **Sala**, **MurosRecortados**, **SenalDeTaberna**, **Tabernera** y **Interactuable**. Los detalles generados se editan en el constructor; no son nodos persistidos individualmente en la escena. Las plantas actuales están pensadas para ese mobiliario; una distribución diferente requiere ajustar el constructor.

El banco genérico `mundo/punto_de_descanso.tscn` se conserva para otros prototipos. No se modificaron fuentes Blender, modelos aprobados, reglas de combate, progresión, encargos ni Documento Maestro.

## Verificación

Resultados y capturas de esta implementación en `../Tabernas`. La prueba de tabernas recorre las dos entradas con WASD, comprueba paredes y piso sin salto, cancela/confirma con botones reales, comprueba la cámara y continúa desde el interior con un guardado aislado. Las regresiones de combate/descanso comprueban las bajas y su reposición mediante el mismo servicio. Las herramientas anteriores de descanso ahora usan `punto_de_atencion()` para alcanzar el mostrador interior.

- **53 comprobaciones de tabernas** en GPU, sin fallos: incluye pasto excluido, giro horizontal libre e inclinación estable, restauración exterior y carga desde dentro.
- **39 de ciclo combate/descanso**, **43 de vida/equipo/natación** y **77 de revisión integrada**, sin fallos. Se conservan bajas, reposición sin duplicados, acceso a Albor, encargos y equipo.
- Las dos herramientas anteriores headless de descanso conservan una advertencia heredada de cuatro ObjectDB al cerrar; la prueba nueva no la presenta. No se modificó el audio para ocultarla.
- Capturas de la cámara de juego: `01_junco_exterior.png`, `01_junco_interior.png`, `02_albor_exterior.png`, `02_albor_interior.png`, descanso de ambos y continuación interior.
- Movimiento/cámara/agua de la isla técnica y encargo real de siete Uscita con entrega completos en GPU. Importación sin ERROR/WARNING y acceso habitual con `/comprobar` correcto, salida 0.
