# Kharzun en el juego principal

> Actualización posterior: [plano para revisar y salida temporal autorizada a Salbruma](KHARZUN_CUEVA_Y_SALIDA_PROVISIONAL.md). La cueva sigue sin construir; la opción de pruebas se ofrece al volver a hablar con Antico después de aceptar su encargo. Las referencias inferiores al antiguo límite son antecedentes.

Integración solicitada expresamente por el creador para probar desde el acceso habitual. La carpeta `C:/Users/Emi/Desktop/Emblema/Codex/EmblemaGodot-Revision` está en `codex/kharzun-principal-20261223`; el lanzador y el acceso del escritorio conservan su ubicación y destino. Base de recuperación `a4c9635` en `codex/revision-github-2026-11-22`; bloque integrado y comprobador en `0252b3d`.

## Cómo probar

1. Abrir **Proyecto Emblema - Jugar**.
2. Elegir **Nueva partida**, clase y subclase; confirmar el nombre.
3. Leer las seis viñetas de llamadas/respuestas y las cinco del despertar. Al terminar, el juego entrega control dentro de la habitación de Kharzun.
4. Salir con E, seguir el objetivo del minimapa hacia la forja y completar el circuito de práctica.
5. Guardar y usar Continuar para recuperar posición, clase e hitos del prólogo, sin repetir la visión completada.

**Continuar conserva el destino guardado**: una partida anterior de Salbruma no se traslada retrospectivamente a Kharzun. Para recorrer este inicio hace falta una partida nueva; el menú mantiene la confirmación antes de sustituir un guardado existente. La copia aislada y su perfil permanecen disponibles para trabajo posterior.

## Contenido integrado

- Selector estable, nombre previo al sueño y lectura gradual de once viñetas. Bordes de bronce solo al completar la página; primer llamado tras un segundo, «Voz en la cueva» desde el principio. El Bardo revela después el nombre La Voz.
- Despertar en la habitación submarina, puerta E y conexión a las calles; forja en cámara seca, con puerta interior visible.
- Capital en piedra/arcilla/arena y agua parda, algas, burbujas, sedimento, pequeños peces de ambiente y superficie vista desde abajo.
- Caminar apoyado y nadar al esprintar; perfil más horizontal, mirada compensada y extremidades animadas. Brújula con plano local y destino de misión.
- Protagonista N1 en las ocho variantes seleccionables, tres rivales N1 y Rastreo del Domador desde N2. La admisión se realiza sin compañero de combate.
- Dos aspirantes encontrados fuera que usan el combate actual dentro del coliseo, con retorno a su ubicación de exploración. Gradas ampliadas y seis figurantes; veterano aparece tras la segunda victoria y mira al acceso. Se conserva el regreso a la forja antes de su prueba.
- Segunda visión tras el veterano y encuentro privado con Antico: reconocimiento de la Marca, oferta de buscar la patrulla, aplazar/aceptar, recordatorio y guardado. No se revela el engaño.
- Preparación visible de la escena y cargador con cierre explícito de su trabajador, también conservados para Salbruma.

No se alteró `project.godot` ni se reconstruyeron escenas grandes de Salbruma. Los cambios de continuidad del nombre de La Voz y del Domador forman parte de las correcciones aprobadas. [Revisión gráfica V5 y capturas](KHARZUN_REVISION_PROLOGO_V5.md) conserva la evidencia visual previa; sus referencias a «solo aislado» son antecedentes anteriores a esta integración.

## Transferencia y protección

Se unió primero la reparación `a4c9635` a la copia validada, resolviendo versiones anteriores en favor del menú/viñetas y guardado ya revisados. El contenido de ejecución resultante conserva el validado en V5. Se comprobaron 393 archivos, 135,6 MiB y ausencia de archivos locales en conflicto antes de actualizar.

El acceso estuvo protegido mediante `.godot/revision_en_curso` durante la transferencia y las pruebas. La incorporación al proyecto principal fue un avance directo de historial en una rama propia; la rama anterior sigue intacta para recuperación. **Marcador retirado después de pasar las comprobaciones.** No se cambió el lanzador, no se mezclaron perfiles ni se publicó en GitHub.

Respaldos de los guardados encontrados y sus SHA-256: `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/IntegracionKharzun/`. Se encontraron el archivo y la copia `.bak` del perfil aislado; no había un archivo principal en la ubicación habitual al hacer el respaldo. El caso heredado de Salbruma se verificó con un archivo válido de formato anterior en un perfil temporal. Los archivos originales respaldados conservaron sus huellas.

Las siete ilustraciones de las viñetas admiten lectura directa PNG si todavía no están importadas. No se ejecutaron importaciones globales, no se trasladó toda la carpeta `.godot` ni se regeneraron modelos o animaciones.

## Verificación de esta integración

[Registros y resultado](arte_fuente/integracion_kharzun_principal/resultado.json).

| Comprobador | Copia | Controles |
| --- | --- | ---: |
| `prueba_integracion_kharzun_principal.gd` | Aislada | 19 |
| mismo, con el destino real del lanzador | Principal | 19 |
| `prueba_ajustes_prologo.gd` | Principal | 30 |
| `prueba_encuentro_antico.gd` | Principal | 31 |

**80 controles en el juego principal y 19 previos en la copia aislada**, con marcador final, cero fallos y sin errores/avisos nuevos. Solo se exceptúa el mensaje conocido del almacén de certificados raíz de Windows.

La prueba principal recorrió el menú real con Domador, sin sustituir el cargador: selección → nombre → visión → habitación física; verificó N1 y Rastreo ausente, minimapa, puerta/peces/superficie, salida E, hito real, escritura y recarga del prólogo con posición y progreso conservados. También comprobó lectura íntegra del guardado heredado y su destino. Las otras pruebas cubren las ocho variantes, rivales, objetivos, gradas y diálogo/persistencia de Antico.

La primera ejecución del comprobador se corrigió antes de validar: su comparación de JSON literal distinguía tipos numéricos tras serializar, y una espera capturaba una referencia de escena ya liberada. Fueron defectos del comprobador; no requirieron cambiar reglas de juego. Las ejecuciones válidas terminaron sin esos problemas.

Estas pruebas fueron sin ventanas y con perfiles temporales; no se repitió la revisión gráfica anterior de 69 comprobaciones. La primera carga todavía puede tardar; ahora permanece visible la espera.

## Punto de continuación

El tramo jugable llega hasta aceptar el encargo de Antico. **La cueva de la supuesta patrulla y el resto del prólogo todavía no están construidos**; el objetivo lo indica como continuación pendiente y no inventa un acceso. Después seguirán los bloques ya definidos de salvación, posada/huida y enlace con Bajíos, cuando se retome ese frente. No se añadieron esas fases por inferencia en esta integración.
