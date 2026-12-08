# Pícaro Duelista · Núcleo jugable

## Alcance · 08/12/2026

El creador retomó las clases después de revisar la muestra de Nerakai. Se incorpora el núcleo del Duelista a la aventura principal, sin inventar los abanicos que Progresión y Clases v16, sección 11, y Maestro v66, 9.10, dejan pendientes. No se ofrecen Asesino, Cazador o Mago como terminados.

Nueva partida → Pícaro → Duelista · Núcleo en prueba. Comienza en nivel 2, igual que las otras clases del prototipo, con 24 PV. Salud documental: 16 en nivel 1 y +8 por nivel. La clase queda fija; el instructor de Guerrero no la transforma. Movimiento, cámara, mapa, misiones, equipo, consumibles y EXP compartidos. El modelo del Portavoz no cambia.

`Probar_Picaro_Duelista.cmd`, en el proyecto y en Emblema, preselecciona la clase con perfil separado `Codex/PerfilesPrueba/PicaroDuelista`. No reemplaza la partida habitual. Comparte preparación con los lanzadores de Clérigo; `/comprobar` importa y abre el menú sin ventanas.

## Núcleo implementado

- **Espada corta y daga:** un básico de Agilidad, una tirada y un impacto mecánico. La daga tiene agarre independiente; no agrega otro golpe o turno oculto.
- **Parry:** acción principal que aumenta Defensa hasta iniciar el siguiente turno propio. Detener un ataque concede una Lectura, como máximo una por activación. No hace daño ni contraataca automáticamente.
- **Lecturas:** hasta tres, persistentes durante el encuentro. Cambiar Guardia no las consume. No se guardan como progreso permanente.
- **Guardia de apertura:** +1 Ataque por Lectura y daño básico completo.
- **Guardia cerrada:** +1 Defensa por Lectura y daño básico reducido. Contrarréplica conserva su identidad de habilidad separada.
- **Cambio de Guardia:** botón debajo de Tu turno/lugar, gratuito y una sola vez antes de ejecutar la principal. No ocupa casilla activa; bloqueado durante resolución, turno rival, fichas y selección de costes.

HUD, ficha y ayuda del básico muestran Guardia, Lecturas y porcentaje real. Parry aparece con su nombre. El inventario ofrece Habilidades con la descripción y los pendientes; no pide aprender pasivas inexistentes ni ofrece Escorpión. El +1 a un atributo N4 usa la confirmación compartida y persiste.

## Aprobaciones y cifras de ensayo

El creador aceptó provisionalmente Parry como principal, **+4 Defensa**, disponible cada turno; básico en cerrada al **75 %** y apertura inicial. Magnitudes editables en `nucleo/combate/kit_duelista.gd` / `kit_duelista_prueba.tres`. En la convención compartida, CD0 permite usarlo al siguiente turno propio, sin repetir la principal en el actual.

Calibración provisional: F10, Ag13, Arc7, Res7, Elo8 (total 45); arma 1d6, precisión +4 y daño fijo +7, además del modificador de Agilidad. Ambas armas representan una única configuración, sin duplicar daño. Con fijo +5, solo 84 % del peor caso inferior terminaba en tres turnos al usar Parry y cerrada. Se ajustó hasta +7 para cumplir el criterio sin retirar el 75 % ni alterar fichas enemigas. El factor de cerrada se redondea antes de aplicar el ajuste común de nivel.

Convención provisional editable: un 1 ofensivo automático no concede Lectura, porque no fue detenido mediante Defensa; `lectura_con_uno_natural` permite revisarlo. El 20 siempre impacta por las reglas globales. Cubrirse, cargar una embestida o fallar sin Parry no concede Lectura. Tope de tres y bonos +1 por Lectura proceden de la ficha.

## Ritmo medido

30.000 duelos del motor real: 1.000 por combinación de nivel 2/3, cinco perfiles existentes y tres conductas. Básicos en apertura; un Parry seguido de básicos en apertura; un Parry seguido de básicos en cerrada. Salud completa, protección inicial, sin Bardo o curativos. Se mide una oportunidad de acción propia; la respuesta rival no es otro turno del jugador.

| Conducta | Mínimo en ≤5, mismo nivel | Mínimo en ≤3, inferiores |
| --- | --- | --- |
| Básicos en apertura | 99,7 % | 99,9 % |
| Parry y apertura | 98,1 % | 99,0 % |
| Parry y cerrada | 97,4 % | 90,1 % |

Todas las combinaciones cumplen en el percentil 90. Media máxima por caso: 3,52 contra iguales y 2,63 contra inferiores. Cero derrotas en esta muestra saludable de comunes; no valida desgaste regional ni jefes. Usar Parry repetidamente sin atacar puede prolongar el combate. No hay victoria automática en tres/cinco turnos. Jefes conservan sus mecánicas.

Datos anteriores/posteriores en `herramientas/resultados/ritmo_duelista_antes_2026_12_08.json` y `ritmo_duelista_2026_12_08.json`. Para repetir solo Duelista, `medir_ritmo_clases.gd` admite un tercer argumento de usuario `duelista` tras ruta de salida y cantidad por caso.

## Compatibilidad y pendientes

KitDeClase y EstiloConHitos extraen el contrato de elecciones/persistencia del Clérigo. Muro/Asedio conservan tipos, datos y comportamiento; Pícaro aporta su kit. El catálogo reconstruye el tipo guardado antes de restaurar Salud. Se conserva la clave histórica `equipo_guerrero`. Ningún guardado anterior se convierte automáticamente en Pícaro.

Pendientes: cuatro candidatos N2, dos pasivas N3, cuatro candidatos N4, mejoras de Parry por nivel y asignación de Contrarréplica. La ficha describe su ventana de dos turnos y CD previsto de dos, sin cerrar el abanico: no se regala como segunda insignia. Asesino necesita insignia/elecciones; Domador tiene núcleo/primera cacería definidos y compañero/órdenes por resolver; Cazador y Mago necesitan desarrollo. Sicario/Profeta siguen en encuentros históricos pendientes de migración. No se declara cerrado Pícaro, todas las clases o el Acto 1.

Espada, daga y gesto originales provisionales. Las pruebas sin ventana verifican agarres/secuencia; la evaluación visual jugando corresponde al creador y no se da por aprobada.

## Verificación

Sin ventanas ni depurador: reglas de Duelista 34, recorrido integrado 17, cinco opciones de menú/archivo aislado 76, acierto de Uscita 49 y ritmo compartido 27 comprobaciones. Agarres de las cinco armas de Guerrero/Pícaro y poses propias de doble arma: 111 sin fallos. Se comprueba que las palmas sigan sus empuñaduras y ejes independientes, sin modificar el esqueleto o la pose originales.

Regresiones de Muro 64, Asedio 36 y su integración 21, reglas v2 36, kit Guerrero 36, pasivas 40 e interfaz de pasivas 25 sin fallos. Movimiento/agua/reaparición y entrega histórica completos. Importación y menú habitual y perfil Duelista sin errores; partida personal no cargada ni sobrescrita. Persiste QA-03, cuatro ObjectDB al cerrar el ensayo histórico de encargo. El rival resistente de la prueba de Parry tiene un patrón explícito de golpe: un rival que se cubre no debe conceder Lectura.
