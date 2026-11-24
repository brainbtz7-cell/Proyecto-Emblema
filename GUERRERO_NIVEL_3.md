# Guerrero de nivel 3: pasivas

23/11/2026. Fuente: Progresión y Clases v16, apartados 5 y 10.4; Maestro v66 para el marco de progresión. El creador eligió implementar este bloque y confirmó penetración de Presión = 1 punto editable y Línea = un único +1 Ataque pendiente, sin acumulación.

## Probar dentro del juego

Al alcanzar nivel 3 aparece «Elegí pasiva (I)» junto a la experiencia. Abrir I lleva a la pestaña Pasivas mientras haya una elección pendiente. Se pueden leer las dos alternativas del estilo activo, pulsar Elegir y confirmar o cancelar. En nivel 2 las alternativas están visibles pero bloqueadas.

La elección no ocupa un botón activo. Se conserva por estilo: aprender una para Especialista y otra para Bárbaro no suma sus efectos; solo se aplica la del estilo activo. Cambiar estilo continúa requiriendo al instructor y no cambia la clase Guerrero. Las elecciones no se reemplazan gratuitamente: el respec de posada de ciudad mayor sigue pendiente. El panel avisa antes de confirmar. No se añade economía ni respec provisional.

Una partida de nivel 3 o superior que todavía no eligió una pasiva conserva la elección pendiente. No se otorgan niveles, experiencia ni una pasiva automática al cargar. Las pruebas elevan el nivel solo en su partida temporal; la partida personal no se modificó.

## Efectos

| Estilo | Pasiva | Comportamiento |
| --- | --- | --- |
| Bárbaro | Furia Ascendente | Cada básico acertado genera una acumulación después de hacer daño. Máximo dos; aportan +1 daño cada una al siguiente básico y se conservan hasta fallar un básico. Un golpe que no es básico no aumenta ni cobra Furia. |
| Bárbaro | Piel de Guerra | La primera vez por encuentro que recibe daño y queda vivo por debajo de 50 % de Salud, obtiene +1 Defensa para el resto del encuentro y Ventaja en el siguiente intento básico. Exactamente 50 % no activa. Curarse y volver a bajar no repite el premio. Sangrado también puede activarla. Si ya comienza herido bajo el umbral, se comprueba al recibir daño, sin premio de apertura gratuito. |
| Especialista | Presión de Palanca | Si el último básico acertó y está disponible, el siguiente obtiene Ventaja y penetración de 1 punto de armadura. Se activa antes de resolver el intento, aunque este falle. Enfría un turno propio posterior; vuelve al subsiguiente. La penetración se combina con refuerzos existentes y nunca resta más armadura que la que tenga el rival. |
| Especialista | Línea Inmóvil | +1 Defensa permanente. Un ataque enemigo fallado deja un único +1 Ataque para el siguiente intento básico; otro fallo no acumula una segunda copia. Defender conserva el bono. Acertar o fallar el siguiente básico lo consume. |

Las preparaciones ofensivas que ya ejecutan un básico inmediatamente también reciben las pasivas de básico. Tajo descendente y Estocada de Contención usan los tipos de acción existentes: su golpe propio no se convierte en básico para activar beneficios extra. No se modificaron sus efectos ni animaciones.

Las acumulaciones, bonos pendientes, activación de Piel y enfriamiento de Presión se reinician al comenzar/reintentar un encuentro. Se guarda la elección, no el estado transitorio de la batalla. Los estados visibles muestran Furia, Piel, Presión preparada/CD y los bonos de Línea. La ficha en Pasivas describe lo aprendido y separa las habilidades activas.

## Alcance actual

Los efectos funcionan en el motor v2 usado por Uscita, Escarión y Krabchio. Asaltantes, capitán, sicario y profeta continúan en el motor anterior y todavía no aplican las pasivas; es el pendiente COM-01. El panel de elección informa esta limitación. No se duplicaron reglas del nuevo motor en el anterior ni se inventaron fichas humanas para ampliar el alcance. El retorno automático y las reglas de misión de esos encuentros se conservan.

## Edición y guardado

- Reglas y textos: nucleo/combate/pasivas_guerrero_nivel_3.tres / pasivas_guerrero.gd. Máximo y daño de Furia, umbral/Defensa de Piel, Defensa de Línea, bono de Ataque de Línea, penetración y enfriamiento de Presión son exportados para editar en Inspector. Los valores abiertos aprobados siguen siendo provisionales.
- Elección: EstiloDelGuerrero incorpora un diccionario opcional pasivas dentro de equipo_guerrero del jugador. La carga acepta solo IDs conocidos y correspondientes al estilo. Un guardado anterior sin ese campo conserva sus datos y deja las elecciones vacías.
- Panel: interfaz/panel_pasivas_guerrero.gd, integrado como pestaña del inventario existente. Jugador valida nivel y ausencia de combate antes de aprender y solicita el mismo autoguardado del resto del progreso.
- Aplicación: motor_de_combate.gd. El adaptador de estilo envía solo la pasiva elegida del estilo activo a partir de nivel 3. Las estadísticas base, piezas de armadura y casillas activas no se alteran.

## Verificación

herramientas/prueba_pasivas_guerrero.gd: 40 comprobaciones de elecciones, compatibilidad, dados/bonos, máximo de Furia, umbral exacto, disparo único de Piel, Sangrado, CD de Presión, límite de armadura, magnitud editable y consumo único de Línea.

herramientas/prueba_pasivas_interfaz.gd: 25 comprobaciones de ascenso, I, bloqueo, confirmación/cancelación, autoguardado, cambio por instructor, recuperación de ambos estilos, ficha, postura simultánea, encuadre del HUD y victoria automática. Usa un archivo propio en .godot con el ID del proceso. Con carpeta de capturas opcional permite revisar las vistas del juego, guardadas en ../CapturasGuerreroNivel3.

Regresiones: kit del Guerrero, inventario/equipo/descanso/natación, HUD/EXP, arena, movimiento/cámara y siete Uscita con entrega. Importación sin ERROR/WARNING. Las advertencias heredadas de objetos al cerrar ciertas herramientas headless siguen en QA-03; se revisan aparte de la importación y de la ejecución gráfica.
