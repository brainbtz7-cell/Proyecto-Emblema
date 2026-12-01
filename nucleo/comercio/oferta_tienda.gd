class_name OfertaTienda
extends Resource
## Consumible admitido tanto para comprar como para vender.
@export var objeto: Consumible
## Pago por una unidad. Cero deja la oferta sin configurar.
@export_range(0,100000,1) var precio_compra := 0
## Pago del mercader al jugador; no puede superar el precio de compra.
@export_range(0,100000,1) var precio_venta := 0
## Unidades al iniciar esta tienda; se guardan y no se reponen al descansar.
@export_range(0,100000,1) var existencias_iniciales := 0

func valida() -> bool:
	return objeto!=null and not objeto.id.is_empty() and precio_compra>0 and precio_compra<=Monedero.MAXIMO and precio_venta>=0 and precio_venta<=precio_compra and existencias_iniciales>=0 and existencias_iniciales<=Monedero.MAXIMO
