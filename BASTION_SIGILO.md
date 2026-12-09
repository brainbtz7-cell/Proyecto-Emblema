# Bastión compacto: infiltración y rescate

**Dificultad vigente · 09/12/2026:** tres patrullas opcionales y ocho coberturas; acopios altos cierran el antiguo atajo recto y dejan un recorrido con esperas protegidas. Conserva sospecha/detección, duelos, Jefe, Capitán y regreso en una incursión. Las dos patrullas/cinco coberturas citadas abajo son el antecedente sustituido. Fauna por timer; descansar ya no la repone. Guía y pruebas: [CORRECCIONES_COSTERAS_20261209.md](CORRECCIONES_COSTERAS_20261209.md).

03/12/2026. Pedido y confirmaciones del creador: **una sola incursión**, bote directo desde Junco, sigilo hasta el Jefe Pesquero, Capitán en ese mismo lugar y regreso juntos al pueblo. Se conservan los siete encargos. Sustituye las dos visitas y los nueve recintos del ramal anterior. Caleta y Campamento quedan reservados para contenido propio; sus fuentes no se destruyen ni se modifica el Documento Maestro.

## Acabado posterior · 04/12/2026

Actualizado el acabado al estilo definido de la costa: piedra con juntas, losas, cornisas y torres de esquina; cajas con madera/herrajes, agua coherente y embarcadero con barca original, apoyo físico y rampa. Se conserva el recinto de 52 × 32, las cinco coberturas, dos patrullas y toda la secuencia de sigilo/Capitán/rescate. La interacción de retirada queda junto al embarcadero. Son detalles originales provisionales de presentación, no una nueva ficha canónica. Informe, capturas y comprobaciones: CONTINUIDAD_RIBERAS_Y_BASTION.md.

## Embarque físico · 04/12/2026

Las dos barcas de los muelles de Junco tienen fondo y casco abiertos con colisión. Saltar dentro, apoyar los pies y usar E para el Bastión; desde el muelle o en el aire no se inicia el viaje. Conserva el requisito del rescate y la advertencia anterior, con el mismo BoteDeViaje. El ensayo independiente comienza dentro de una barca. Detalle: ARENA_FACHADAS_Y_BARCAS.md.

## Recorrido vigente

1. Después de la emboscada, aceptar **Rescata al jefe pesquero**. En el muelle de Junco, E en la barca muestra una advertencia de peligro y permite cancelar para prepararse.
2. El bote lleva al **Bastión Sumergido**, recinto de 52 × 32 m con desembarco, coberturas, patrullas y cautiverio conectados físicamente. No hay cargas, fundidos o rótulos de salida entre esas partes.
3. Dos vigías patrullan de ida y vuelta. Sus conos amarillos representan la vista y se recortan contra obstáculos. La sospecha crece al exponerse; `?` y una barra avisan antes del descubrimiento. Romper la visión la disipa. Las cajas tienen colisión y bloquean los rayos de vista.
4. Se puede llegar al jefe evitando ambos combates. Si un vigía descubre al jugador, abre el **combate v2 habitual**, independientemente del nivel del protagonista. Al ganar desaparece, su baja se guarda y continúa la infiltración. No añade premios/objetivos de misión distintos.
5. E junto al jefe registra `liberar` y activa automáticamente **La última marea**. El Capitán intercepta la salida allí mismo, con su modelo/ficha y límite de 15 turnos ya existentes. No hay dos soldados obligatorios ni segunda expedición. No permite acciones libres, curación o cambio de equipo durante este desenlace.
6. Al ganar se regresa con fundido a una entrada segura de Junco, conservando los PV restantes. El jefe vuelve a su puesto y el rescate se entrega mediante su mecanismo existente. **La última marea se entrega en el tablón**, conservando sus 20 monedas de prueba y recibos únicos. Las siete entregas siguen habilitando Albor/La Voz.

Antes de encontrar al jefe se puede usar el bote de retirada, prepararse en Junco y regresar. Descansar repone fauna común, sin reponer vigías de esta misión. Saltar, nadar, mover la cámara, inventario, posturas, habilidades y motor de combate no se rehacen.

## Probar sin retroceder la aventura

El acceso normal sigue siendo la misión y la barca del muelle. Una partida que ya completó el rescate y al Capitán conserva ese avance; no se reinicia para mostrar el contenido nuevo.

Para revisar la incursión desde cero, ejecutar **Probar_Bastion_Sigilo.cmd**. Inicia una partida de ensayo junto a la barca, con los cinco encargos previos entregados y rescate activo. El archivo de guardado se dirige a `.godot/ensayo_bastion_<proceso>.json`, con guardado automático desactivado. No lee ni reemplaza `user://partida.json`. Su ventana se identifica como ensayo; no abre editor ni depurador. El acceso se creó, pero no se ejecutó una ventana durante el trabajo: su arranque se verificó en headless.

## Configuración y fuentes

- `mundo/salbruma/bastion_compacto.tscn`: composición editable del recinto. **Coberturas/** contiene cinco prefabs con tamaño/colisión; **Puestos/** contiene los dos marcadores y rutas recolocables. El suelo, ribera, muros y pilares originales están en `bastion_compacto.gd` y `terreno_bastion_compacto.gd`. Sin arte final o assets externos.
- `personajes/centinela_de_sigilo.gd/.tscn`: reutiliza AsaltanteKlaimyr/CriaturaDePrueba. Velocidad, recorrido y percepción editables. Valores técnicos de prueba: vista 10 m, cono 70°, descubrimiento .85 s, olvido 1 s, contacto cercano .9 m, pausa de patrulla 1.1 s. Sin ruido, agacharse, ejecuciones o alarma global inventados.
- `mundo/sigilo/cobertura_de_sigilo.gd/.tscn`: caja original reutilizable, visible en editor; mover/redimensionar mantiene unida su colisión. Conserva hijos de autoría que no genera el prefab.
- `mundo/salbruma/incursion_de_sigilo.gd`: coordina los dos vigías, bajas, recuperación y regreso. Tras ganar a una patrulla hay 1.25 s de margen configurable para recolocarse. No cambia tiradas, daño o atributos.
- `interfaz/indicador_de_sigilo.gd`: sospecha del recinto, ocultada al salir o abrir otras interfaces. Brújula muestra vigías; plano local muestra barca/cautiverio, sin flechas falsas de etapas anterior/siguiente.
- `rama_klaimyr.gd`: instancia solo este recinto y reutiliza BoteDeViaje para entrada, retirada y regreso final. El bote incorpora una advertencia opcional vacía por defecto para conservar los viajes de Cayo/Riscabruna.
- Rescate comparte su liberación/acompañamiento/entrega previos. `encuentro_de_junco.gd` conserva los tres IDs históricos, pero desactiva Soldado01/02 en este escenario y usa solo Capitán. La emboscada de Junco conserva sus tres duelos consecutivos.
- Encargo permite un hito previo opcional. La última marea exige `liberar` del rescate, o un rescate ya entregado por compatibilidad; no aparece antes de encontrarlo en una partida nueva.

## Guardados y recompensas

Revisión geográfica **3**. Las coordenadas de cualquiera de las nueve salas antiguas se adaptan al desembarco nuevo; posiciones de costa/Riscabruna no se vuelven a desplazar. Un guardado nuevo dentro del Bastión se conserva sin otra migración. No se borran PV, EXP, inventario, recibos, misiones o bajas.

Las patrullas conservan punto de ruta, posición, orientación y bajas. Los dos soldados vencidos de la expedición antigua se consideran vigías ya vencidos; conservan las claves de experiencia `mision:<ultima_marea>:Soldado01/02`. Guardar/continuar o descansar no vuelve a premiarlos. Capitán conserva su clave y su recompensa anterior.

Si ya se había entregado el rescate, La última marea puede resolverse directamente contra el Capitán pendiente. Si se guarda después de encontrar al jefe, se retoma junto a él con el desenlace bloqueado hasta resolverlo, sin repetir el sigilo ni duplicar la liberación. No se presenta esto como persistencia del estado interno de todos los turnos de combate: conserva el hito y reanuda el encuentro pendiente.

## Verificación y límites

52 comprobaciones nuevas: ruta completa a pie sin ser visto con las patrullas reales; visión frontal/trasera/alcance/coberturas; sospecha y recuperación; detección y duelo real; baja persistente; guardado tras encontrar al jefe; Capitán único; regreso automático con jefe/PV; siete entregas y monedas únicas; migración de la antigua segunda visita y soldados vencidos.

Cierre verificado: **791 comprobaciones, sin fallos**: sigilo 52, posturas/emboscada/costa 39, reconocimiento 57, desbloqueos 400, motor 36, Riscabruna/Bardo 100, rediseño 76 y comercio 31. Movimiento/cámara/agua y encargo Uscita adicionales con salida 0 y `ENCARGO_V2_FINAL: true`. Arranque independiente del ensayo verificado en headless (`ENSAYO_SIGILO_ARRANQUE: true`). Importación Godot sin ERROR/WARNING. Solo la herramienta histórica de desbloqueos conserva el aviso de cuatro ObjectDB al cerrar (QA-03); las nuevas pruebas y el ensayo no registran errores/avisos.

Todos los procesos sin ventanas y con archivos temporales. Plano `../BastionSigilo/Bastion_Compacto_Plano.png` extraído de colisiones, rutas y puntos reales; **no es una captura de la cámara del juego**. No se afirma una nueva revisión gráfica manual. La revisión visual y el ajuste fino de dificultad por el creador siguen abiertos.

No se modifica el modelo aprobado del protagonista, sus armas, fichas de rivales, posturas, habilidades, `project.godot`, Documento Maestro, partida personal o remoto. La escena grande `salbruma.tscn` retira el viejo recorte y desactiva los dos marcadores de combate obligatorios; los interiores nuevos pertenecen a una escena aparte.
