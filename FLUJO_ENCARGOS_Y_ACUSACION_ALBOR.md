# Encargos visibles y acusación del Profeta

09/12/2026. Cambios solicitados expresamente en el chat, integrados en la aventura principal. Este pase sustituye las indicaciones anteriores sobre entregar los pedidos del pescador y sobre el momento de la aparición musical del Bardo.

## Probar con la partida habitual

Abrir `Jugar_Proyecto_Emblema.cmd` en Emblema → **Continuar**. No hay que reiniciar. Se conservan identificadores de objetos/encargos, cantidades, recompensas, inventario, experiencia, equipo y derrotas únicas.

1. El objeto de seis puntos de curación se llama **Poción de curación**. Su ID sigue siendo `curacion_prueba`: las pociones guardadas, compras y recompensas siguen siendo el mismo objeto.
2. El pescador de la entrada explica el tablón. **Pesca bajo asedio** y **Equipo para sobrevivir** se aceptan y entregan en el tablón de Junco. No requieren volver a hablar con él. Conservan las siete unidades, el casco/protección de cabeza y el protector de cola, sus requisitos y premios únicos. El solicitante sigue siendo el pescador.
3. El Bardo conserva el saludo de Junco y su salida, pero después espera oculto y sin música. Aparece sentado tocando en el bosque recién cuando **Pesca bajo asedio está entregada**. Aceptar o cumplir siete lomos sin entregar no alcanza. Las partidas que ya la entregaron conservan el acceso al músico; el encuentro definitivo y su compañía en HUD no cambian.
4. Un contacto pendiente indica expresamente **Hablar con el jefe pesquero**, **Hablar con el guardia**, etc., tanto en el botón del anuncio como en su estado. El detalle ya contiene la instrucción y el diario conserva el contacto. No es una conversación remota ni transporta al jugador al NPC.
5. Los tres acopios de **Levanta las defensas** muestran una exclamación amarilla elevada mientras el encargo está activo y ese acopio falta construir. Su marca desaparece al levantarlo y se reconstruye correctamente al continuar.
6. La exclamación del tablón señala exclusivamente anuncios disponibles que todavía no se tomaron. Una consulta ya registrada, un encargo activo o una entrega pendiente no la mantienen encendida. El tablón sigue pudiendo abrirse con E.
7. Dos grupos separan **Disponibles y en curso** de **Completados**. Un objetivo cumplido que todavía debe entregarse permanece en el primer grupo. El historial no permite volver a cobrar premios.
8. Todas las misiones activas se muestran en el HUD: la principal conserva su detalle y las demás tienen título/objetivo/contador en filas compactas. Incluye las de La Voz. No se sustituyen por el antiguo texto de «+N en el diario».

## Regreso del Cayo: acusación y huida

Tras derrotar al sicario y leer la nota, volver en el bote de Albor inicia el evento existente de acusación. Hay un desembarco breve caminando hasta el inicio del muelle; después el **Profeta aparece en persona**, con tres habitantes detrás. Es una presentación visual, sin duplicar su enemigo de combate ni permitir luchar contra la multitud. Se representan los tres vecinos reales de la investigación, ocultando temporalmente sus figuras y colisiones habituales para que no estén en dos sitios a la vez; al terminar se restauran sus puestos e interacciones, también si se continúa a mitad de la carrera.

El Profeta acusa falsamente al Portavoz de haber asesinado al vecino. La viñeta usa el rostro de su **referencia aprobada**, sobre el diálogo existente. La frase es un texto provisional editable basado en el pedido, sin introducir nuevas revelaciones de trama.

Al terminar el diálogo, el protagonista **corre solo hasta la salida de Albor**, por el muelle, la calle y el paso libre entre el ayuntamiento y las casas. Se utiliza su controlador normal: aceleración, colisiones, apoyo y animación de carrera. No se simulan pulsaciones ni se teletransporta a través del pueblo. La multitud queda detrás en señal de persecución, sin poder alcanzar/dañar al jugador. Movimiento manual, salto, inventario y nuevas interacciones quedan bloqueados durante el evento.

En el límite se utiliza el fundido habitual y la entrada existente del **Sendero de los Faros**. Allí vuelve el control. El encargo sigue pidiendo regresar a Junco con la nota; la acusación cuenta una sola vez y no se cambian las pruebas posteriores, el acompañamiento del jefe o el combate final del Profeta.

La fase y el punto del recorrido se guardan. Continuar durante la carrera la retoma sin repetir la acusación. Los guardados históricos que ya tenían el hito de acusación no lo vuelven a ejecutar. Un respaldo técnico editable devuelve el control ante un atasco inesperado, sin trasladar al personaje; la ruta verificada completa no utiliza ese respaldo.

Para repetir toda esa parte sin alterar una partida avanzada puede usarse el acceso separado **Probar_Sicario_Buitre.cmd**: vencer al rival, leer la nota y tomar el bote de regreso. Usa el encuentro y la aventura reales con progreso temporal.

## Archivos y configuración

- `objetos/consumibles/curacion_prueba.tres` y `nucleo/objetos/consumible.gd`: nombre visible, sin cambio de ID, curación o economía.
- `nucleo/encargo.gd` y los dos recursos del pescador: `entrega_en_tablon`, indicación de entrega y mensajes de recompensa.
- `personajes/dador_de_encargos.gd` y `mundo/junco/junco.gd`: orientación del pescador hacia el tablón, conservando su figura/ubicación/identidad.
- `personajes/apariciones_del_bardo.gd`: espera tras el saludo y condición de entrega efectiva antes de tocar en el bosque.
- `personajes/tablon_de_encargos.gd`, `interfaz/panel_tablon.gd`: exclamación por anuncio sin tomar, nombres de contactos y grupos separados.
- `interfaz/seguimiento.gd`: filas adicionales para todos los encargos activos.
- `mundo/salbruma/defensa_de_junco.gd`: marcas de los acopios pendientes, reutilizando la exclamación existente.
- `mundo/salbruma/acusacion_y_huida_albor.gd`: texto, ruta, desembarco, separación de la multitud y tolerancias editables en el Inspector. Registro persistente `IntrigaAlbor/AcusacionYHuida`, con fase y próximo punto; sin cambio de formato global de guardado.
- `mundo/salbruma/intriga_de_albor.gd`: enlaza ese evento al regreso con la nota y mantiene los contadores existentes.
- `jugador/jugador.gd`: destino guiado temporal sobre el movimiento existente; fuera de la secuencia el control se conserva.
- `interfaz/dialogo.gd`: diccionario editable de retratos por personaje. `interfaz/retrato_profeta.tres` recorta la copia intacta de la imagen aprobada en `interfaz/retratos/profeta_aprobado.png`; su procedencia está registrada.
- Herramientas: `prueba_flujo_anuncios_y_acusacion.gd`, `captura_flujo_anuncios_y_acusacion.gd` y adaptación de ensayos previos al historial separado, el bosque demorado y la huida automática.

No se cambiaron `project.godot`, escenas grandes, modelos fuente, clases, combate, mapas, Documento Maestro o remotos. No se incorporaron paquetes ni assets externos. Las viñetas usan las referencias ya suministradas; no se presenta este paso como un guion completo de viñetas para todos los NPC.

## Verificación

Perfiles y registros temporales bajo `Codex/FlujoEncargosAlbor`, sin tocar la partida habitual ni abrir editor/depurador visible.

- 40 comprobaciones del flujo: nombre/ID/efecto de la poción; explicación del pescador; aceptación y entrega real en el tablón; espera del Bardo; contactos concretos; señales; grupos/historial; HUD; regreso en bote; Profeta/multitud/retrato; bloqueo de entrada manual; carrera y carga real a mitad de la huida; salida y contador único. Cero fallos.
- 34 comprobaciones de las apariciones del Bardo: saludo, salida física, espera hasta entregar, instrumento/música, guardado y encuentro definitivo. Cero fallos.
- Investigación completa de Albor terminada: testimonios, Sicario, nota, guardado/carga, regreso, acusación/huida, Junco, jefe, pruebas, Profeta y La Voz. Salida 0, sin fallos.
- Regresiones de movimiento/cámara/agua y encargo base: salida 0 y `ENCARGO_V2_FINAL: true`. Importación/arranque habitual verificados. Persiste el aviso histórico QA-03 de cuatro ObjectDB al cerrar algunos ensayos; no se presenta como corregido por este pase.
- La prueba de viaje distingue el traslado intencional bajo negro del movimiento manual; se mide por cuadros físicos, sin confundir el cambio de muelle con una caminata.

Capturas reales: `arte_diseno/flujo_encargos_y_acusacion` (tablón/contacto, historial, valla/HUD, cuatro misiones, viñeta y carrera).

- [Tablón y contacto concreto](arte_diseno/flujo_encargos_y_acusacion/01_Tablon_contacto_concreto.png).
- [Historial separado](arte_diseno/flujo_encargos_y_acusacion/02_Tablon_completados.png).
- [Valla marcada y dos misiones](arte_diseno/flujo_encargos_y_acusacion/03_HUD_y_defensa_pendiente.png).
- [Cuatro misiones activas](arte_diseno/flujo_encargos_y_acusacion/04_Cuatro_misiones_en_HUD.png).
- [Acusación del Profeta](arte_diseno/flujo_encargos_y_acusacion/05_Profeta_y_multitud_vineta.png).
- [Carrera automática](arte_diseno/flujo_encargos_y_acusacion/06_Huida_automatica.png).
