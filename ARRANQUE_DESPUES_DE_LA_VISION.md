# Entrada después de la visión

> Actualización posterior: [Kharzun ya está integrado en el juego principal](KHARZUN_EN_JUEGO_PRINCIPAL.md). Nueva partida entra al prólogo desde el acceso habitual; las referencias de este registro a una copia exclusivamente aislada o a entrada nueva directa a Salbruma describen el estado anterior.

Reparación acotada sobre la versión habitual `a0edef3`, solicitada por el creador al informar que «Proyecto Emblema - Jugar» no arrancaba después de la visión. No incorpora Kharzun ni cambia la partida, selección de clases, misiones, terreno o modelos del juego habitual.

## Hallazgo y reparación

En la reproducción sin ventanas, la visión terminó correctamente y Salbruma llegó a crear un protagonista activo, pero la preparación/instanciación tardó unos 45 s. El rótulo de espera pertenecía al menú oculto por el fundido: el jugador permanecía en negro sin información. El cierre también dejó un aviso de 84 instancias retenidas con el cargador anterior.

Se reutiliza el cargador de la copia aislada: un `Thread` único, carga normal del recurso y recogida/cierre explícitos; la escena se instancia desde el hilo principal. Un control independiente del menú oculto muestra «Preparando Salbruma…» y luego «Entrando a Salbruma…», sin porcentajes inventados. Se garantiza un fotograma de esa pantalla antes de instanciar el mundo. Si falla la carga, se retira el control y se devuelve el menú con su mensaje de error.

Archivos de juego cambiados:

- `interfaz/menu/preparacion_de_escena.gd`.
- `interfaz/menu/espera_de_escena.gd` (nuevo).
- `interfaz/menu_principal.gd` (cuatro líneas de integración).

La primera carga todavía puede tardar alrededor de un minuto en esta PC. Este arreglo permite ver que se está preparando el mundo; no convierte su construcción completa en una carga instantánea. Los 45 s anteriores y 35 s posteriores fueron mediciones de diagnóstico sin ventanas y con estados de caché distintos: no constituyen una comparación controlada de rendimiento.

## Validación y protección de la partida

Antes de aplicar, módulo y flujo se verificaron en la copia aislada: seis controles de espera/triangulación, ocho del cómic/retorno y seis de precarga limpia. La ejecución gráfica aislada cargó Salbruma en aproximadamente 74 s y permitió mover al personaje; doce verificaciones, incluyendo capturas y el detalle previo del nado. La reparación real de la carpeta habitual pasó después el recorrido visión → nombre → cierre → Salbruma → protagonista activo → salida del modo menú: cuatro controles, marcador final y sin errores o avisos de recursos. Se admite solo el mensaje conocido del almacén raíz de certificados de Windows.

El acceso quedó temporalmente protegido mediante `.godot/revision_en_curso` durante la aplicación y comprobación. **Marcador retirado al terminar correctamente.** Respaldos exactos en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/ArranquePrincipal/anterior`; base y huellas en `base.json`. La partida habitual y la de la prueba aislada conservaron sus SHA-256. Todas las ejecuciones usaron perfiles temporales y guardado automático desactivado.

Registros: `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/Kharzun/arranque_principal_antes.log`, `arranque_principal_despues.log`, `carga_y_nado_visual.log`. Captura de la espera y llegada jugable en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/Kharzun/prologo_visual_v5/`.

Para probar: volver a abrir **Proyecto Emblema - Jugar**. La prueba de Kharzun sigue siendo **Probar_Kharzun_Aislado.cmd**, con su perfil propio. Sin publicación remota ni cambios a Windows.
