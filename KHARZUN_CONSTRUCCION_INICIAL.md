# Kharzun: primer bloque construido en la copia aislada

**Actualización posterior:** revisión gráfica autorizada y completada; [correcciones, tres combates reales y capturas](KHARZUN_REVISION_3D.md). Las restricciones de no ejecutar ventanas que se describen más abajo corresponden a la construcción anterior a ese permiso.

Estado: escena recorrible y primer circuito jugable preparados exclusivamente en `C:/Users/Emi/.codex/worktrees/ajustes-companeros/EmblemaGodot-Revision`. El juego habitual sigue en `a0edef3`; no se trasladó esta construcción a su carpeta ni se publicó en GitHub. Falta revisión gráfica autorizada para valorar el acabado y la cámara frente a los planos.

## Abrir esta copia

Doble clic en [Probar_Kharzun_Aislado.cmd](Probar_Kharzun_Aislado.cmd), también copiado al directorio principal Emblema. Abre el menú de la copia aislada con un perfil propio en `Codex/Revisiones/Kharzun/perfil_jugable`.

Para comenzar: Comenzar aventura → Nueva partida → clase/subclase → Empezar aventura → primera visión/nombre → Continuar a Kharzun. Continuar recupera la partida de esta copia; no usa la habitual. La partida antigua sin la opción de origen conserva su entrada a Salbruma. Reiniciar desde pausa vuelve al menú si hay que elegir de nuevo la identidad.

WASD y cámara habituales; E para hablar, aceptar una prueba y entrar/salir de la forja. En calles inundadas Shift desplaza nadando y al soltar recupera el apoyo. Dentro de la cámara seca se usa locomoción terrestre. El nombre, la clase y sus ocho estilos jugables se conservan.

## Construcción y circuito

Huella urbana de 260 × 112 m, posiciones de forja/posada/patio/coliseo y reservas del plano V2. La primera construcción utiliza geometría original por código, fachadas macizas, remates escalonados y paños de arcilla; no se copiaron los edificios romanos de Riscabruna. Las reservas dan volumen a la capital sin introducir encargos o NPC nuevos. Son masas de arquitectura para revisar, no edificios finales con todos sus interiores.

Agua y niebla **pardas** (`594b37`), piedra marrón, arcilla y arena. Sedimento discreto y algas en bordes mantienen la lectura submarina. Esta corrección del creador también corresponde al agua y sustituye el tratamiento azulado de las láminas anteriores. No se agrega superficie oceánica visible o un sonido de agua continuo.

1. Entrar por E en la forja. El viaje usa el mismo fundido existente y lleva a una cámara seca cerrada, con entrada de retorno, banco y yunque. El interior está separado físicamente del exterior; el acceso por fundido no fija todavía una tecnología de esclusa o barrera mágica.
2. Hablar con el forjador para recibir el objetivo. El primer duelo se habilita; el segundo espera que el primero esté superado. Ambos conceden un material de práctica único, registrado por hito y visible en el seguimiento del origen.
3. Volver al forjador con los dos materiales. Se confirma la confección del arma correspondiente a la clase/estilo, usando el catálogo existente. El equipo previo de los duelos es de instrucción: conserva las reglas del arma seleccionada y se identifica así en combate. No se duplica el inventario ni se cambia de clase.
4. Ir al coliseo y aceptar la prueba individual. Reutiliza el motor/interfaz/arena actuales, sin legado, compañero visible o EXP adicional. Empieza con vida completa; reintento de derrota y retorno automático de victoria conservados. Se restaura la vida al terminar estas prácticas, para que el bloque de instrucción no bloquee el progreso por falta de curación.
5. Tras superar el coliseo, el bloque termina y conserva el punto `segunda_vision`. No se inventan ni se ejecutan la siguiente visión, Antico, la trampa o la llegada a Bajíos fuera de cámara.

Las puertas y calzadas se mantienen a nivel; bordes de patio abiertos y coliseo con acceso ancho. El cerramiento visible da contexto al límite técnico de altura completa, comprobado al nadar. Las armas siguen ocultas en exploración según la presentación actual.

## Parámetros y archivos

- `mundo/kharzun/ajustes_kharzun.gd/.tres`: colores, densidad, altura/velocidad/respuesta del nado y textos provisionales de admisión. No se añaden frases de La Voz.
- `aspirante_1.tres`, `aspirante_2.tres`, `veterano.tres`: fichas provisionales editables de nivel 2, PV 22/24/28. Resto de cifras en los mismos recursos; sin alterar fichas de Salbruma.
- `construccion_kharzun.gd`: geometría, entradas, masas de reserva y material original. Coordenadas siguen el plano aprobado; detalle arquitectónico todavía sujeto a revisión visual.
- `jugador_de_kharzun.gd`: especialización local del controlador; no cambia el movimiento de Salbruma. Usa la presentación de nado existente. No añade buceo libre, oxígeno, una animación externa o nuevas reglas para otros biomas.
- `estado_bloque.gd` y `progreso_del_origen.gd`: hitos únicos y fase, serializados mediante el guardado existente. Una escritura fallida revierte el avance. Recargar conserva forja/duelos/coliseo resueltos.
- `kharzun.gd/.tscn`: escena principal, interacción, diálogo, cámara de interior, ambiente y HUD compacto del objetivo.
- `nucleo/guardado.gd`: campo opcional `inicio.origen_kharzun`, sin cambiar versión ni intervalos. Nuevas partidas de esta copia entran a Kharzun; partidas anteriores sin el campo siguen en Salbruma.
- Menú y primera visión: ruta y botón adecuados para cada partida. La escena de visión conserva su ejecución anterior; el formato de viñetas sigue como propuesta separada para incorporar después.

## Comprobaciones y límites

**164 comprobaciones aprobadas sin ventanas**, con perfiles temporales:

- 39 del bloque real: construcción/apoyo, requisitos, escritura fallida sin recompensa, hitos únicos, armas de ocho estilos, motor actual y retorno de una victoria controlada, experiencia numérica conservada, ausencia de compañero, salida del nado antes de combatir, acceso por E/fundido a la cámara seca, apoyo tras nado, límite exterior y recarga real del checkpoint.
- 43 de visión/nombre/recuperación y compatibilidad con partidas anteriores.
- 68 de menú, selección, fundidos y fallos de carga, con destino mínimo.
- 14 del autoguardado, respaldo e intervalo conservado de 120 s.

Marcadores finales y ausencia de errores/avisos de recursos comprobados; solo se admite el aviso conocido del almacén de certificados de Windows. [Registros](arte_fuente/kharzun_bloque_inicial/verificacion.json).

Durante la construcción inicial no se realizaron capturas o revisión gráfica. La revisión posterior sí recorrió y capturó el bloque con permiso; no se realizaron simulaciones masivas o calibración estadística de los tres rivales. El resultado de coliseo se controla en el motor para verificar la conexión y persistencia, no se presenta como una victoria jugada manualmente. Las cifras son provisionales y el objetivo de duración de combates conserva el criterio ya acordado.

La revisión posterior comprobó fachadas/materiales, agua parda, visibilidad, cámara interior y nado en el recorrido real; su guía distingue el acabado provisional del contenido terminado. Forjador/aspirantes/veterano usan provisionalmente el modelo Klaimyr existente; sus diseños propios y animaciones de oficio no se inventaron. No se gastaron créditos ni se incorporaron assets o paquetes externos.
