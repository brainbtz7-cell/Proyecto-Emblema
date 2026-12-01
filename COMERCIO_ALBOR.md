# Comercio de Puerto Albor · 01/12/2026

## Alcance aprobado y desbloqueo

Continuación del ciclo de equipo (EQ-04). El creador aprobó valores provisionales y editables: **20 monedas de prueba** por entregar **La última marea**, curativo existente a **5**, venta por **2** y **3 unidades iniciales**, sin reposición automática. No se fija una economía final ni moneda canónica.

Se conserva el Documento Maestro v66: el comercio de Albor se restablece al resolver el conflicto del profeta. El puesto exige **El rostro del engaño en COMPLETADO**, estado que ya establece el cierre narrativo existente con La Voz. No cambia ese cierre, las misiones ni sus requisitos. Antes, el mercader permite consultar con E y explica que el puesto sigue cerrado. Las monedas pueden recibirse antes de llegar a Albor.

## Probar

1. Entregar La última marea en el tablón de Junco. El saldo se ve en **I**, en la cabecera del inventario. No se paga al aceptar o cumplir sin entregar.
2. Completar el arco actual de Albor y cerrar los diálogos de su desenlace y de La Voz.
3. Acercarse al **Mercader de Albor**, junto al puesto de la plaza, y pulsar **E**. Comprar 1 cuesta 5; Vender 1 paga 2. Se muestran saldo, unidades del puesto y las que llevás, precios y recuperación de PV.
4. **Esc** cierra y devuelve el control. **I → Consumibles** contiene lo comprado y usa la curación existente de hasta 6 PV, solamente durante exploración.

Solo se comercia el curativo de prueba. El primer conjunto de armadura, las llaves y los objetos de misión mantienen sus fuentes y no se pueden vender en este puesto. Vender un curativo aumenta en una unidad las existencias; descansar no crea unidades nuevas. Un ciclo comprar/vender cuesta 3, sin generar dinero.

## Compra, venta y persistencia

- Saldo empieza en cero. Monedero guarda saldo y recibos de recompensas; pago de misión y recibo se conceden juntos. Recibir cero o una recompensa ya cobrada no altera el saldo.
- La transacción valida precio, objeto admitido, existencias, propiedad, saldo y límites enteros. No hay cobro o pérdida parcial al fallar. Saldo, bolsa y existencias cambian antes de emitir las señales que programan el autoguardado. Se rechaza reentrada durante esa notificación.
- Comprar suma al mismo inventario de consumibles; vender/usar conserva los recibos de secretos. No permite reclamar otra vez un arbusto o roca por vender su premio.
- Stock se guarda en el nodo persistente **MercaderAlbor**, sin cambiar su ruta o posición. No se reinicia al descansar o volver a abrir la tienda. El puesto no guarda qué botón estaba seleccionado.
- Al continuar una partida anterior con La última marea ya entregada, recupera las 20 monedas una vez y las autoguarda sin EXP extra. Si no se entregó, no hay regalo. Reabrir, gastar o descansar no vuelve a pagar. Los guardados anteriores sin registro del puesto comienzan con sus tres unidades.
- Campos nuevos opcionales: Jugador.monedero y MercaderAlbor.existencias; versión JSON conservada. Filtra saldos/stock inválidos, fracciones, negativos y desbordes. Un campo de existencias explícitamente malformado no repone mercadería.
- La tienda pausa el mundo, oculta HUD de exploración y devuelve ratón/pausa al cerrar. Se libera al cambiar escena incluso con el puesto abierto. Los botones también comprueban proximidad, vida, desbloqueo y ausencia de combate/diálogo.

## Configuración

- **nucleo/comercio/economia_prueba.tres:** nombre de la moneda.
- **encargos/puerto_junco_ultima_marea.tres → recompensa_monedas:** importe del pago; cero no entrega. Comparte procedimiento de recompensas con las llaves y las piezas.
- **objetos/comercio/albor.tres:** nombre, encargo requerido y lista de OfertaTienda (Consumible, precio_compra, precio_venta, existencias_iniciales). La venta no puede superar la compra; una oferta sin precio válido queda deshabilitada.
- **personajes/oficios/mercader_costero.tscn:** prefab existente conserva figura y colisión; script de servicio hereda DadorDeEncargos y oculta el globo de misiones. Herrero conserva su función ambiental.

Cambiar un pago ya cobrado no lo concede otra vez; los recibos son únicos por encargo. Cambiar existencias_iniciales no repone un puesto ya guardado. No se editan partidas personales para probar cambios.

## Verificación

- Comercio aislado **31/31**: compra/venta, saldo y existencias, propiedad, precios inválidos, serialización, cantidades malformadas, límites y observadores que ven la transacción completa sin permitir reentrada.
- Puesto en Salbruma **36/36**: aceptación/objetivo sin pago anticipado, entrega real del tablón, bloqueo por arco de Albor, cierre y visión existentes, interacción E, pausa/HUD, precios, compra/venta, autoguardado conjunto, inventario/curación, agotamiento, descanso, compatibilidad y cambio de escena con tienda abierta.
- Oficios **21/21** en headless, Bajíos **60/60**, primer conjunto **58/58** y desbloqueos **369/369**: total **575 comprobaciones sin fallos**. Las dos mediciones previas de vértices deformados de uñas requieren render y se omiten explícitamente sin ventana; no cuentan como aprobadas ni se modifica el modelo.
- En una ejecución previa el bot falló en un waypoint del desvío de Bajíos. El reintento completo pasó sin cambiar terreno, colisiones ni movimiento; no se determinó la causa de ese fallo aislado. Se conserva como límite de reproducibilidad de la herramienta, no se atribuye a la fauna sin evidencia.
- Importación final: salida 0, sin ERROR/WARNING. Las herramientas nuevas de comercio no registran errores/avisos. Desbloqueos y la herramienta histórica de movimiento conservan el aviso heredado de cuatro ObjectDB al salir (QA-03). Movimiento/cámara/agua completados, salida 0.

Registros en ../ComercioAlbor. Todo con Godot 4.7.2 --headless y consola oculta. No se abren juego/editor/depurador ni se afirma inspección gráfica de esta pantalla; se comprueban tamaños y estados de los controles.

## Continuación

EQ-04 queda parcial: primer puesto funcional de consumibles. Siguen pendientes mercancías/equipo adicional, otros puestos, precios y recompensas finales, materiales ordinarios y recetas para el herrero. La forja y el vestuario 3D intercambiable conservan sus decisiones y frentes propios. No se amplía el mapa.

No se modifica salbruma.tscn, project.godot, modelos aprobados, terreno/cámara/movimiento, Documento Maestro, la partida personal ni el remoto. No se agregan assets externos. La reducción aprobada del daño del Uscita a 1–3 se conserva.

Verificación general cerrada: movimiento/cámara/agua y encargo Uscita con ocho combates y entrega completados sin ventanas, ambos con salida 0; ENCARGO_V2_FINAL: true. Registros finales sin ERROR ni SCRIPT ERROR; sin cambios a la partida personal o al remoto.
