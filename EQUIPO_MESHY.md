# Equipo del Portavoz generado en Meshy

Generación: 14/12/2026. Integración terminada: 15/12/2026.

Las cuatro apariencias están activas sobre el protagonista Meshy, tanto en exploración como en la arena y el inventario. Sustituyen visualmente las prendas simples de la integración anterior; esas prendas se conservan como respaldo. No se añaden objetos, premios, bonificaciones, ranuras ni cambios de guardado.

| Ranura / objeto existente | Apariencia nueva | Triángulos del conjunto montado |
|---|---|---:|
| Torso / `tutorial_piece` | Peto de cuero con hombros articulados y canal para la cresta dorsal | 4144 |
| Cabeza / `casco_sencillo` | Arnés abierto de cuero; rostro, ojos y cresta descubiertos | 2986 |
| Brazos / `brazales_sencillos` | Dos brazales cortos con abertura orientada hacia las crestas naturales | 3692 |
| Cola / `protector_cola` | Protección pequeña articulada sobre la base de la cola | 2072 |

Total: 12.894 triángulos adicionales cuando se llevan las cuatro piezas. Cada diseño lleva una textura de color de 2048 × 2048; el par de brazales comparte textura. N1 entregó color, no mapas de normales/PBR independientes; se usan materiales estándar con rugosidad 0,8 y metalicidad 0, ajustables. No se altera el material del cuerpo.

## Corrección posterior del agarre y la marcha · 15/12/2026

Corregida orientación de la muñeca izquierda con escudo; maneral añadido al escudo temporal. Postura de transporte más relajada al caminar con parámetros editables y sin alterar ataques. Verificación ampliada a 106 controles sin ventanas/debugger; revisión visual pendiente del creador. Detalle en [ARMAS_MESHY_PLAN.md](ARMAS_MESHY_PLAN.md); las prendas, recompensas y texturas de este documento no cambian.

## Procedencia y presupuesto

La biblioteca conectada no contenía armaduras compatibles. El creador eligió cuatro generaciones con Meshy T3 (`meshy-t3-preview`) y textura N1 (`meshy-n1`) 2K, con presupuesto previsto de 84 créditos: cuatro generaciones texturizadas y cuatro ajustes de tamaño. Se hizo una generación y un ajuste por diseño; no hubo regeneraciones, retexturizados ni remallados adicionales de pago. Las correcciones posteriores fueron locales.

Saldo observado antes: 1245; después: 1171. La diferencia observada es 74 créditos; la consulta de saldo no proporciona un desglose por operación, por lo que no se atribuye un descuento ni un coste individual distinto al presupuesto previsto. IDs de tareas y parámetros en `arte_fuente/equipo_meshy_20261214/tareas_tamano.json`; estado y hashes en `procedencia.json`. Los cuatro trabajos y sus ajustes finalizaron correctamente. No se almacenan enlaces firmados ni datos personales de la cuenta.

Las referencias originales creadas para cada pieza, con sus prompts completos, están en `arte_diseno/equipo_meshy_20261214`. Los GLB descargados están intactos en `arte_fuente/equipo_meshy_20261214/originales`. Ambas carpetas quedan fuera de la importación por sus `.gdignore` superiores. Las tareas no devolvieron una etiqueta de licencia; conservar la procedencia y comprobar las condiciones aplicables de la cuenta antes de distribuir los modelos como archivos independientes. No se publicaron ni compartieron externamente.

## Edición y montaje

- Catálogo activo: `jugador/modelos/armaduras_meshy_generadas.tres`, editable en el Inspector. Relaciona cada ID de objeto con su escena de apariencia.
- Recursos finales: `objetos/modelos/armaduras/meshy_generado/`. Sus materiales y texturas son compatibles con el renderizador actual.
- `jugador/equipo_visible_meshy.gd` reutiliza el montador existente y su mismo esqueleto. Si no hay apariencia en el catálogo, conserva el recurso simple anterior. El inventario y las estadísticas siguen en sus sistemas actuales.
- Medidas de adaptación: `arte_fuente/equipo_meshy_20261214/ajustes_montaje.json`. Son ajustes visuales provisionales en metros sobre el modelo de 1,9 m, no reglas de raza.
- Reconstrucción local: ejecutar Blender con `--background --python herramientas/blender/adaptar_equipo_generado.py`. Requiere el cuerpo preparado de la integración anterior, indicado por `cuerpo_blend`; se puede cambiar esa ruta. Primero ejecutar `preparar_portavoz_meshy.py` si falta ese archivo. No necesita Meshy, conexión, créditos ni paquetes adicionales.
- El torso toma pesos del cuerpo, restringidos a columna/hombros; el arnés sigue la cabeza; cada brazal sigue su antebrazo; el protector sigue los seis huesos de cola. Máximo cuatro influencias por vértice, sin nuevos colliders. Se conserva UV/textura al ajustar geometría y abrir el canal dorsal.
- Se corrigió el límite visual de extensión de brazos a 1,5 en `portavoz_meshy.tscn`: las estocadas bajas de lanza/tridente podían separar la palma del mango 5–6 cm tras asentarse la animación. El montaje de armas sigue a 1,18 m; el cambio no altera daño ni alcance mecánico.

Para volver a las cuatro prendas simples anteriores, vaciar `piezas` en el catálogo. Para sustituir una sola, quitar esa entrada o asignar otra escena compatible. Los objetos obtenidos en la partida continúan siendo los mismos; no se entrega el conjunto completo automáticamente.

## Verificación y límites

Godot 4.7.2: importación terminada y 60 controles aprobados sin fallos, tanto sin ventanas como en una revisión gráfica breve autorizada con Compatibility. Se comprobaron las cuatro texturas 2K, equipar/quitar/reequipar, Defensa total 4, dimensiones, marcha/carrera, diez juegos de armas y poses relevantes, natación, impacto único, copias independientes, retrato de inventario y arena. La prueba espera a que termine la mezcla de carrera a reposo antes de medir las poses; mantiene la tolerancia de palmas de 1,5 cm.

Capturas de frente, espalda y cortes revisadas; archivos y registros en `Codex/Revisiones/EquipoMeshy_20261214/`. Todas las ejecuciones usaron perfiles temporales y audio Dummy, sin leer o alterar la partida habitual. Los registros contienen un error del entorno al leer el almacén de certificados de Windows; no hubo errores de scripts/materiales en estas verificaciones finales. La revisión aislada no sustituye un recorrido completo del Acto 1 ni garantiza ausencia de intersecciones en todos los fotogramas.

También terminaron con salida 0 los modos sin ventanas `prueba` y `encargo` de `herramientas/captura.gd`: caminar, salto/doble salto, cámara, escalones/retorno desde agua y flujo de caza/entrega de siete objetivos (`ENCARGO_V2_FINAL: true`). Registros `regresion_movimiento.log` y `regresion_encargo.log`; mismo aviso del almacén de certificados. Registros específicos finales del equipo: `prueba_validada.log` y `revision_validada.log`.

Los diseños y medidas quedan sujetos a valoración del creador. Persisten los límites del modelo base: dedos sin articulación individual y animaciones específicas todavía pendientes, descritas en `MODELO_MESHY_KLAIMYR.md`. No se rehízo la anatomía ni se añadieron esos clips en esta tarea.
