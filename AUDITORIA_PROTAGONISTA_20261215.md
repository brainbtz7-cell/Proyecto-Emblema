# Revisión del protagonista, clases y equipo · 15/12/2026

Chequeo de la implementación real de Godot 4.7.2. El creador generará los modelos 3D después; este pase no solicita generaciones, descargas, compras ni créditos Meshy. Las láminas aprobadas se conservan como referencia.

## Problemas reproducidos y corregidos

### Las manos podían seguir un punto equivocado

`ArmaDelGuerrero.portar()` mueve los nodos auxiliares de palma para acompañar el clip de marcha. La siguiente pose calculaba la orientación del brazo auxiliar con una posición inicial, pero dejaba su nodo Mano en la posición modificada. Así se podía mantener contacto con ese punto auxiliar mientras la empuñadura física quedaba lejos. Cambiar el objeto durante la marcha podía guardar además esa posición alterada como nuevo reposo.

Se restaura la posición local original de cada palma antes de resolver la pose. El montaje neutral se conserva en el propio nodo Mano, también al reequipar o duplicar el modelo. Las posiciones originales de las escenas continúan siendo editables.

La prueba ampliada mide contra el objeto: empuñadura derecha, centro del arco izquierdo, maneral del escudo, daga secundaria y eje del mango de las armas de dos manos. Antes fallaban las diez combinaciones en carrera y después de detenerse, con separaciones de hasta unos 73 cm en la muestra. Después quedan por debajo de la tolerancia de 1,5 cm, también al reequipar en marcha. Esto comprueba contacto geométrico; no demuestra ausencia de todas las intersecciones de malla.

### Pícaro y Domador atacaban desde fuera del alcance visual

La separación inicial estándar de la arena ronda los 6,81 m. Duelista/Asesino sólo avanzaban 17 cm y Domador permanecía en su puesto. La muestra registraba impactos a 6,64/6,81 m, aunque el alcance visual declarado es de 0,72/0,48/1,90 m para espada, dagas y látigo.

Ahora cierran la distancia durante la preparación visual, ejecutan su gesto y regresan a la posición inicial. El cálculo común respeta el alcance ya declarado y transforma las coordenadas si el rival pertenece a otra jerarquía. No retroceden para buscar distancia si ya están al alcance. Velocidad, tiempos mínimos y paso final del Pícaro son editables en los scripts de gestos.

Sólo se mueve el modelo de la arena: no cambian tiradas, daño, iniciativa, acciones, recompensas, cuerpos de exploración o posición mecánica del encuentro. Los gestos siguen notificando un único impacto. En Asesino la segunda daga conserva su segundo gesto visual sin duplicar daño.

### Descripción del Domador desactualizada

La selección anunciaba todavía que sólo estaba integrada la primera cacería. El kit ya contiene Uscita, Escarión, Krabchio y Desgarracarnes especiales. Se actualizó la descripción para reflejar Acoso y las órdenes implementadas, indicando que el modelo del compañero espera integración.

## Estado comprobado por clase

| Clase / variante | Equipo inicial actual | Presentación actual |
|---|---|---|
| Guerrero · Especialista | Lanza; tridente como alternativa del estilo | Estocadas procedurales y agarre de dos manos; conservan sus gestos diferentes |
| Guerrero · Bárbaro | Mandoble; hacha como alternativa del estilo | Cortes importados `Charged_Slash` / `Attack`; no se sustituyen por estocadas |
| Clérigo · Muro | Maza y escudo | Corte procedural, escudo con maneral y mano izquierda orientada para sujetarlo |
| Clérigo · Asedio | Vara larga y escudo | Proyectil desde `SalidaMagica`, aura y otros efectos existentes; no usa el corte del hacha |
| Pícaro · Duelista | Espada corta y daga | Aproximación corregida, ataque y regreso; guardias/Parry conservados |
| Pícaro · Asesino | Dos dagas | Aproximación corregida y dos gestos visuales dentro del impacto existente |
| Explorador · Domador | Látigo | Aproximación corregida, correa articulada y respuesta abstracta del compañero |
| Explorador · Cazador | Arco | Tensado, flecha en vuelo, destensado; mano izquierda sostiene el arco |

Las ocho opciones están en el catálogo jugable y conservan clase, variante y arma al restaurar sus datos. Se verifica el rechazo de un arma inexistente para cada una. Guerrero sigue bloqueando armas de estilos no aprendidos o sin técnica confirmada; cambiar entre los aprendidos conserva la clase. Este chequeo no agrega clases ni habilita cambios de clase.

## Protagonista, armaduras y copias

- Modelo Meshy del creador activo, con sus materiales y normales, 35 huesos y doce clips originales más reposo neutral. No se altera el diseño corporal en este pase.
- Marcha, carrera, transición al aire/aterrizaje y reposo comprobados con las diez combinaciones, incluso con orientación girada y cambio de objeto durante la marcha. El clip no añade un segundo desplazamiento al controlador.
- Cuatro prendas detalladas ya montadas: torso/hombros, arnés abierto de cabeza, brazales y protección de cola; conservan ranuras, propiedad y Defensa. La prueba existente comprueba montaje/texturas, quitar/reequipar y copias.
- La arena y el retrato de inventario usan el modelo actual. El esqueleto y la biblioteca de animación de la copia son independientes; el retrato queda congelado y sin locomoción/audio propios.
- Natación oculta el equipo y lo restaura al salir; la cápsula y las mecánicas de movimiento existentes se conservan.

## Ajustes pendientes, en orden recomendado

1. **Clips específicos de arma sobre este rig.** Fuera de los dos cortes pesados y locomoción, buena parte de las acciones mantiene una presentación procedural. Priorizar lanza/tridente, maza/escudo y daga/espada; después tiro de arco y látigo. No asignar el mismo corte a todas las armas. Aprovechar los clips originales sólo tras ajustar su orientación, contacto y recuperación.
2. **Dedos y deformación del agarre.** El rig fuente no articula todos los dedos. Las palmas pueden tocar la empuñadura sin que las garras se cierren alrededor. Necesita rig/pesos y poses de mano, no sólo mover el arma.
3. **Revisión visual de prendas y extensión de brazos en movimiento.** El límite de extensión de IK del modelo sigue en 1,5; permite llegar a los objetivos actuales, pero puede alargar demasiado el brazo en poses exigentes. Conviene adaptar objetivos/poses al cuerpo y reducirlo después de revisar el resultado, sin volver a separar las manos. Verificar hombros, brazales, cola y rodillas en ataques, carrera y nado. No se declara resuelta toda superposición de superficies sin verla.
4. **Pies y acciones sin clip específico.** La marcha/carrera usan clips nativos, pero el adaptador Meshy no aplica la corrección individual de suelo del modelo anterior. Revisar visualmente pendientes/escalones, deslizamiento al frenar y apoyo durante ataques. Salto, natación, defensa y reacción a impactos aún tienen componentes provisionales.
5. **Sustituir armas temporales al recibir los modelos.** El juego conserva geometría procedural; las once láminas aprobadas todavía no son once modelos integrados. Ajustar origen, escala, ejes y empuñaduras de cada entrega sobre el protagonista; conservar los dos agarres del asta, el maneral del escudo y la salida mágica. Cuerda, flecha y correa flexible siguen necesitando animación propia.
6. **Compañero del Domador.** Sus cuatro fases base/N4/N7/N10 tienen referencias separadas para Meshy. El efecto abstracto y el HUD actuales no constituyen su modelo animado ni un sistema de evolución visual integrado. Esperar las entregas 3D para montarlo y revisar transiciones.

Estos pendientes distinguen trabajo artístico/de animación de reglas ya integradas. No se agregaron habilidades, cifras de balance ni hitos de progresión nuevos. La prioridad siguiente recomendada es ajustar poses y clips de armas al protagonista actual, antes de multiplicar apariencias.

## Verificación realizada y límites

Cuatro verificaciones breves, secuenciales, exclusivamente `--headless`, audio Dummy y perfil temporal en `Codex/Revisiones/Auditoria_Protagonista_20261215/PerfilPrueba`:

| Comprobación | Resultado final |
|---|---|
| `herramientas/prueba_portavoz_meshy.gd` | 106 controles, 0 fallos |
| `herramientas/prueba_presentacion_clases_meshy.gd` | 104 controles, 0 fallos |
| `herramientas/prueba_cazador_presentacion.gd` | 20 controles, 0 fallos |
| `herramientas/prueba_paneles_clases_n4.gd` | 15 controles, 0 fallos |

Total: **245 controles aprobados**. La nueva prueba reprodujo primero el fallo de alcance y después el de contacto físico; los registros anteriores se conservan fuera del repositorio junto a los finales. No se confunde el contacto de un proxy con el de una pieza visible.

Sin errores de script observados en estos controles. El entorno imprime al iniciar `Failed to read the root certificate store` desde Windows; es un error del almacén de certificados del anfitrión, no una verificación limpia de todo el registro. Los procesos finalizaron con código 0 tras las correcciones.

No se abrió debugger, editor, juego ni capturas fuera de pantalla. No se ejecutaron importación global, recorrido completo del mapa, simulaciones numerosas de balance ni pruebas pesadas. La comprobación visual de deformaciones/intersecciones, calidad de animación y todos los materiales de la aventura queda pendiente de una revisión autorizada. El perfil de partida habitual no se utilizó.

## Archivos del pase

- `efectos/arma_del_guerrero.gd`: restauración y conservación del montaje de palmas.
- `efectos/gestos_de_combate.gd`: destino común de contacto visual.
- `efectos/gestos_duelista.gd`, `efectos/gestos_domador.gd`: acercamiento/retorno y ajustes expuestos.
- `nucleo/catalogo_de_clases.gd`: texto vigente del Domador.
- `herramientas/prueba_presentacion_clases_meshy.gd`: regresión del actor/objetos reales y de las ocho variantes.
- Este informe y entradas en los documentos vivos/guías del modelo y armas.

Sin cambios a GLB, texturas, escenas grandes, `project.godot`, reglas de combate o formato de guardado. Sin publicación remota.
