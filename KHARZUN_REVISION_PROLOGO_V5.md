# Revisión gráfica del prólogo · V5

> Actualización posterior: [Kharzun ya está integrado en el juego principal](KHARZUN_EN_JUEGO_PRINCIPAL.md). Nueva partida entra al prólogo desde el acceso habitual; las referencias de este registro a una copia exclusivamente aislada o a entrada nueva directa a Salbruma describen el estado anterior.

El creador autorizó expresamente abrir la revisión 3D aislada y pidió capturas. También informó que «Proyecto Emblema - Jugar» no entraba después de la visión, y confirmó ese acceso al consultarlo. Trabajo sobre `8937617`, sin unir Kharzun al juego habitual ni modificar su partida.

## Resultado de la revisión

- **Entrada:** recorrido real del menú y once viñetas sin reemplazar la precarga; entrega control en la habitación, N1, apoyado en el suelo. La brújula interior indica Salida y la exterior Forja; objetivos cambian con la progresión.
- **Nado:** cuerpo horizontal, mirada hacia el frente y compensación repartida, examinados en cuatro fases con cámara cercana y desde la de juego. Se observan extensión/barrido de brazos y alternancia de piernas; al soltar esprint vuelve a apoyar. Armas ocultas durante nado, caminata y cámara habitual conservadas. Las capturas de inspección están identificadas como tales.
- **Forja:** puerta visible desde dentro, viaje físico a pie hacia ella y salida E a la calle. Forjador accesible sin atravesar el banco; cámara seca y vuelta por materiales conservadas.
- **Coliseo:** conversaciones exteriores abren el motor actual sobre el centro de su arena. Tres victorias reales con tres ataques básicos cada una en esta semilla de revisión, sin alterar PV rivales ni forzar el resultado. Protagonista devuelve la exploración a su posición anterior. Veterano ausente antes de dos victorias, disponible tras forjar el arma y orientado al acceso oeste; gradas visibles durante los duelos, seis figurantes en sus niveles superiores. Recorrido por la entrada y continuidad a la segunda visión aprobados.
- **Ambiente:** peces agrupados en movimiento y lámina del agua vista por debajo, incluida captura desde la cámara de juego. Peces geométricos y espectadores con figura robusta existente son decoraciones provisionales, no especies o diseños nuevos consolidados.

## Errores encontrados y corregidos

La ejecución real detectó dos problemas que las verificaciones sin render no habían cubierto:

1. El recorte circular de edificios del minimapa podía entregar contornos degenerados. Ahora rechaza dimensiones no válidas, elimina puntos coincidentes, triangula y valida antes de enviar triángulos al render. Mantiene las huellas recortadas, calles, objetivos y brújula. Casos de contorno cerrado, sin área y puntos inválidos comprobados.
2. Las transformaciones de peces decorativos provocaban avisos de interpolación física desde el reloj visual. Se desactiva la interpolación física en ese MultiMesh de ambiente: su movimiento sigue siendo visual, sin colisiones. Las ejecuciones gráficas finales no volvieron a emitir ese aviso.

El primer intento técnico no pudo guardar imágenes en la carpeta externa a los permisos del proceso y fue descartado. La revisión válida usó una salida habilitada dentro del área de trabajo, terminó con marcador final y guardó las capturas que se muestran; no se cuentan intentos fallidos como controles aprobados.

## Acceso principal reparado

La carpeta del acceso principal seguía en `a0edef3`, con la primera visión anterior y entrada a Salbruma. La reproducción de ese código confirmó que completaba la visión y creaba un protagonista activo en aproximadamente 45 s, pero sin mostrar la preparación sobre el negro; además avisaba de 84 instancias retenidas al cerrar.

Se preparó y verificó una reparación independiente: `espera_de_escena.gd` muestra preparación/entrada como hijo independiente, por encima del menú oculto, y garantiza un fotograma antes de instanciar el mundo. El cargador utiliza el trabajador único con recogida y cierre explícitos ya probado en la copia aislada. Error de carga retira la espera y devuelve el menú. No se alteraron misión, clases, mundo o modelos de la carpeta habitual.

Esa reparación se aplicó en **`a4c9635`** a la carpeta habitual, con respaldo previo y marcador temporal de protección del acceso; marcador ya retirado. El diagnóstico completo posterior visión → Salbruma → protagonista activo pasó cuatro controles y cerró limpio. Partidas habitual/aislada conservaron sus SHA-256. Más detalle en `C:/Users/Emi/Desktop/Emblema/Codex/EmblemaGodot-Revision/ARRANQUE_DESPUES_DE_LA_VISION.md`.

La carga gráfica de Salbruma con esta ruta también terminó en la copia aislada: alrededor de 74 s en esa primera ejecución y control de movimiento comprobado. **La construcción inicial sigue siendo costosa**; el arreglo evita una espera negra sin información, no promete carga instantánea ni una aceleración medida de forma controlada.

## Evidencia y verificaciones

[Galería de 23 capturas originales](arte_fuente/kharzun_revision_prologo_v5/index.html).

| Ejecución | Controles | Estado |
| --- | ---: | --- |
| `revision_visual_prologo_v5.gd` | 50 | Gráfica autorizada; visión, habitación, minimapa, nado, forja, tres duelos y retornos |
| `revision_visual_carga_y_nado.gd` | 12 | Gráfica autorizada; detalle, espera visible, Salbruma real y movimiento |
| mismo, `--solo-nado` | 7 | Cuatro encuadres corregidos para mostrar todo el cuerpo y superficie desde la cámara de juego |
| `prueba_espera_de_escena.gd` | 6 | Sin ventanas; espera y triangulación robusta |
| `prueba_primera_vision.gd` | 8 | Sin ventanas; lectura, cancelación, retorno, clase, nombre y guardado |
| `prueba_precarga_limpia.gd` | 6 | Sin ventanas; carga, recogida repetida, cierre y descarte |
| diagnóstico del acceso principal reparado | 4 | Sin ventanas, proyecto habitual y perfil temporal; entrada real a Salbruma |

**69 controles gráficos + 20 ligeros de la copia aislada + 4 del acceso principal**, todos con marcador final y cero fallos. Los 109 controles previos son antecedente y no se suman de nuevo. Registros y JSON de resultado junto a la galería; originales externos en `C:/Users/Emi/Desktop/Emblema/Codex/Revisiones/Kharzun/`. Solo se exceptúa el aviso conocido del almacén de certificados raíz de Windows. No quedan instancias de revisión abiertas.

## Cómo probar

- **Proyecto Emblema - Jugar:** versión habitual reparada, continúa a Salbruma y muestra la espera de carga.
- **Probar_Kharzun_Aislado.cmd:** menú/viñetas, habitación, forja y coliseo de esta copia, con partida independiente.

Kharzun sigue siendo una revisión aislada. Cueva de Antico, resto del prólogo y traslado del bloque completo al juego principal continúan fuera de este pase. Sin compras, créditos Meshy, publicación en GitHub o cambios de configuración de Windows.
