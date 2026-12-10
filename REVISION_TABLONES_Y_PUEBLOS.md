# Encargos, acompañantes y accesos de pueblos

**Actualización posterior · 10/12/2026:** Riscabruna ya integra catorce encargos, M7 y el constructor/La Voz; el HUD, reacciones y presentación también se ajustaron. Estado vigente, migración, datos editables y límites en [COHERENCIA_Y_RISCABRUNA_14.md](COHERENCIA_Y_RISCABRUNA_14.md). Los apartados siguientes conservan sus auditorías históricas; las indicaciones de siete encargos o distritos siempre abiertos ceden ante esta integración. Cumbre/Serrabeak/Tableta y capacidades propias del constructor siguen pendientes.

**Actualización posterior del 09/12:** los dos pedidos del pescador ahora se entregan en el tablón; el Bardo del bosque espera a entregar la primera misión. Contactos concretos, grupos de anuncios/historial, todas las misiones en HUD y nueva acusación/huida del Profeta están detallados en [FLUJO_ENCARGOS_Y_ACUSACION_ALBOR.md](FLUJO_ENCARGOS_Y_ACUSACION_ALBOR.md). Las descripciones siguientes conservan el antecedente de implementación y ceden ante ese cambio.

09/12/2026. Cambios autorizados en el chat, sobre la aventura principal de Salbruma. No se reconstruyen clases, combate, misiones ni modelos aprobados. No hay assets o paquetes externos nuevos.

## Cómo probar

Abrir `Jugar_Proyecto_Emblema.cmd` en Emblema y elegir **Continuar**. No hace falta empezar de nuevo. Las partidas anteriores dentro de Albor retoman una sola vez en su entrada segura, conservando clase, habilidades, equipo, inventario, experiencia, vida, misiones y compañero.

- **E ante un tablón:** lista local de anuncios disponibles, activos y entregados. Elegir un anuncio y su acción. Los futuros permanecen ocultos hasta cumplir requisitos. Las entregas realizadas siguen figurando como historial.
- Los pedidos simples se aceptan allí y se entregan al NPC actual. Los anuncios que necesitan contexto permiten **Consultar al solicitante**: queda una consulta pendiente en el diario, sin activar objetivos, enemigos o premios antes de hablar con él. Esa consulta se guarda. Confirmar con el personaje inicia el mismo encargo.
- **Tab → Compañeros:** elegir Canción de Iniciativa o Canción de Ataque. Una sola equipada; los valores siguen siendo +1 editables, sin cambiar daño ni clase. Se conserva al guardar y se copia al iniciar cada combate. No puede cambiarse durante combate, emboscada o travesía.
- El Bardo reclutado aparece en un espacio del HUD con su retrato y bono; no corre detrás del jugador ni ofrece una interacción con E. Sus encuentros físicos previos de Junco, bosque y camino a Riscabruna se conservan.
- Los diálogos identificados como Bardo/Bardo viajero muestran el rostro aprobado. Es una primera presentación con retrato sobre el diálogo existente; las viñetas narrativas completas con fondos y nuevas elecciones siguen pendientes de su guion y arte.

## Distribución de anuncios aprobada

| Pueblo | Aceptación directa en tablón | Contacto previo |
| --- | --- | --- |
| Junco | Pesca bajo asedio; Equipo para sobrevivir | Jefe pesquero: Levanta las defensas. Guardia: Mermar sus filas, Sospechas en la calma y Rescata al jefe pesquero. |
| Albor | La gruta olvidada; Arena de tierras lejanas; Caparazones de la isla; aviso de El testigo silenciado tras desaparecer el vecino | Habitante desconfiado: Dudas razonables. Líder: El rostro del engaño. |
| Riscabruna | Cazadores cazados; Reforzando las minas | Jefe: Anúnciate ante el mandamás, Ecos bajo la roca, El nidal herido y El peso de la verdad. El remanente caprino conserva el encuentro local de Los olvidados de la veta. |

**Echa luz sobre tanta oscuridad** puede aceptarse desde el tablón de Albor o de Junco: mostrar la nota al jefe ya es su primer objetivo, por lo que no se añade otra charla de preparación. **El peso de la verdad** presenta las pruebas y cierra en una misma visita al jefe, sin una aceptación de menú adicional ni premios duplicados.

**La última marea** conserva su inicio automático al encontrar al jefe secuestrado. El tablón la registra después; no exige regresar del Bastión para aceptarla. El aviso del testigo solo informa su desaparición y el viaje al Cayo: no anticipa el cadáver, sicario o nota. El remanente no se anuncia antes de iniciar su encuentro. Las misiones de **La Voz** permanecen en el diario privado y no son anuncios públicos.

Los dos distritos de Riscabruna tienen tablón y comparten estado/solicitantes: no duplican encargos, premios ni vecinos. Siguen vigentes siete encargos por pueblo. La ampliación narrativa de Riscabruna a catorce sigue pendiente.

## Pueblos y movimiento

**Riscabruna:** los seis vecinos dadores/de oficio miran hacia los accesos de sus edificios, y la tabernera hacia su sala. Se corrige la orientación del modelo, sin girar colisiones o edificios. Las galerías públicas reciben el acceso continuo que faltaba. Los pasos interiores conservan su fundido y puntos de retorno.

**Albor:** conserva extensión, seis construcciones domésticas/de servicio y ayuntamiento, sin sumar casas. Reparto entre las dos filas, plaza de oficios, llegada y embarcadero. Taberna y cinco casas recolocadas; habitantes de gruta, pescadora, barquero, instructor, mercader, vecino desconfiado y tablón repartidos. El patio del líder, sus pruebas y acceso condicionado se conservan. Suelo, vista desde el exterior y plano emplean las posiciones compartidas.

**Muelles:** la separación anterior trasladaba el centro de cada tramo de Albor conservando su longitud, generando huecos y cantos demasiado altos entre ellos. Ahora se reconstruyen por ambos extremos transformados: madera, barandas y colisiones continúan juntas. Junco conserva sus barcas abordables y embarque al Bastión.

**Escaleras y umbrales:** rellano de las casas elevadas de Junco extendido sobre su plataforma y rampas también para galerías públicas de Riscabruna. El personaje salva cantos bajos con comprobación de techo, espacio frontal y apoyo firme; altura máxima editable de 0,32 m. No actúa en salto, natación o combate y no convierte los límites altos en escalones. El salto y doble salto mantienen sus alturas.

**La Voz:** Desentraña los misterios de la montaña ya contaba llegar a Riscabruna. Ese hito ahora se completa automáticamente, también al continuar una partida que lo dejó por entregar. No exige volver a una entidad física. El llamado posterior a la Cumbre de la Tableta sigue separado. Diario, mapa y seguimiento usan una indicación común de entrega que no inventa un cuerpo para La Voz. Se corrigen dos pistas mineras que todavía indicaban descansar para reponer fauna; la reposición vigente es individual a tres minutos.

## Configuración y archivos

- `nucleo/encargo.gd` y los `.tres` de encargos: contacto, detalle, conversación incluida en objetivo, cierre en conversación, inicio por evento y ocultación narrativa. Los textos complementarios son de prueba editables y solo explican objetivos existentes.
- `nucleo/encargos.gd`: solicitudes de contacto serializadas; las partidas activas anteriores no reciben otra visita obligatoria.
- `personajes/tablon_de_encargos.gd` y `interfaz/panel_tablon.gd`: lista de anuncios regionales, con el mismo recurso y estado que utilizan los NPC. Se reutiliza el visual/colisión del tablón existente.
- `personajes/dador_de_encargos.gd`, `mundo/salbruma/intriga_de_albor.gd` y recursos: detalles, contacto del rescate con el guardia y cierre sin doble aceptación.
- `personajes/encuentro_bardo.gd`, `apariciones_del_bardo.gd`, `interfaz/menu_de_pausa.gd`, `interfaz/interfaz.gd` y `interfaz/dialogo.gd`: compañía en HUD, canción desde Tab y retrato en diálogos. Sus bonos y condiciones de reclutamiento se conservan.
- `interfaz/retrato_bardo.tres` y `interfaz/retratos/`: AtlasTexture sobre la referencia aprobada existente, sin alterar la imagen; procedencia registrada. Se copia al directorio de interfaz porque `arte_fuente` no se importa/exporta como recursos del juego.
- `mundo/albor/distribucion_espacial.gd`: posiciones de solares y actores editables. `albor.gd` y `mundo/salbruma/elementos_de_salbruma.gd` conservan las uniones de pasarelas, vistas y geometría.
- `jugador/jugador.gd`, `mundo/junco_muestra/edificio_muestra.gd`, `mundo/riscabruna_ciudad/edificio_urbano.gd` y `servicio_en_edificio.gd`: accesos físicos y orientación de tabernera. `mundo/riscabruna/riscabruna.gd`: orientación, tablones y cierre del hito de llegada.
- `mundo/salbruma/salbruma.gd`: revisión geográfica 8, entrada segura para partidas anteriores de Albor. No cambia el formato global de guardado.
- `interfaz/seguimiento.gd`, `mapa_de_salbruma.gd` y diario: indicaciones de entrega y contactos pendientes.
- Herramientas: `prueba_tablones_y_accesos.gd`, `captura_revision_tablones.gd` y actualización de ensayos anteriores de tablones/Bardo/integración para representar el nuevo flujo.

## Verificación

Perfiles y archivos temporales bajo `Codex/RevisionTablones`, sin tocar la partida habitual. Sin editor o debugger visibles.

- 62 comprobaciones de anuncios, contacto con el NPC real, compañía/canciones, todos los accesos, muelles, presentación de pruebas y carga real de un guardado antiguo: cero fallos.
- 80 comprobaciones de integración/migraciones de Riscabruna: cero fallos. Los dos tablones se distinguen de los siete habitantes originales al verificar que no se duplicaron vecinos.
- 32 comprobaciones de las apariciones del Bardo: saludo, salida, bosque, instrumento, persistencia, reclutamiento e identidad única: cero fallos.
- 58 comprobaciones de los encargos mineros y 74 de viajes/Bardo/bonos en combate: cero fallos.
- Investigación completa de Albor mediante conversaciones, viajes, Sicario, nota, regreso, Profeta y La Voz: completada.
- Regresiones de movimiento/cámara/agua y encargo base: salida 0; salto simple 1,57 m, doble salto 2,91 m y `ENCARGO_V2_FINAL: true`.
- Importación final sin errores. Sigue registrado QA-03: cuatro ObjectDB al cerrar algunos ensayos históricos, sin presentarlo como corregido por este pase.

Capturas reales de Albor, orientación, HUD, Tab, tablón y diálogo en `arte_diseno/revision_pueblos_tablones`. El acceso habitual continúa siendo `Jugar_Proyecto_Emblema.cmd`.

- [Albor redistribuido](arte_diseno/revision_pueblos_tablones/02_Albor_distribucion_y_muelle.png).
- [Habitante de frente y compañero en HUD](arte_diseno/revision_pueblos_tablones/03_Riscabruna_habitante_de_frente.png).
- [Canciones desde Tab](arte_diseno/revision_pueblos_tablones/04_Tab_companeros.png).
- [Anuncios del tablón](arte_diseno/revision_pueblos_tablones/05_Tablon_de_encargos.png).
- [Diálogo con el retrato aprobado](arte_diseno/revision_pueblos_tablones/06_Dialogo_con_retrato.png).
