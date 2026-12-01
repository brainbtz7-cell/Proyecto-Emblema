extends SceneTree
## Transacciones y datos inválidos sin escenas, archivos personales ni azar.
const ID := "curacion_prueba"
var total := 0
var fallos := 0

func _initialize() -> void:call_deferred("correr")
func verificar(valor: bool, mensaje: String) -> void:
	total += 1
	if not valor:fallos += 1
	print("COMERCIO: ",mensaje," = ",valor)

func correr() -> void:
	var catalogo: CatalogoTienda = preload("res://objetos/comercio/albor.tres").duplicate(true)
	var puesto := EstadoTienda.new()
	puesto.configurar(catalogo)
	var bolsa := BolsaConsumibles.new()
	var monedero := Monedero.new()
	verificar(monedero.saldo==0 and puesto.existencias[ID]==3,"saldo inicial vacío y tres unidades aprobadas")
	verificar(puesto.ofertas[ID].precio_compra==5 and puesto.ofertas[ID].precio_venta==2,"precios aprobados y editables")
	verificar(not puesto.comprar(ID,bolsa,monedero) and bolsa.cantidad(ID)==0 and puesto.existencias[ID]==3,"sin saldo no entrega ni descuenta stock")
	verificar(not puesto.vender(ID,bolsa,monedero) and monedero.saldo==0,"sin objeto no paga venta")
	verificar(not puesto.comprar("tutorial_piece",bolsa,monedero) and not puesto.vender("llave_cofre_marismas",bolsa,monedero),"equipo y llaves fuera del catálogo")
	verificar(not monedero.gastar(-1) and not monedero.recibir(0),"rechaza cantidades monetarias no positivas")
	verificar(monedero.recibir(20,"encargo:prueba") and not monedero.recibir(20,"encargo:prueba") and monedero.saldo==20,"pago de misión único por origen")
	verificar(bolsa.reclamar("secreto",ID,1),"existencia previa de un secreto")
	var observados := {"cantidad":0,"consistentes":true,"reentrada":false}
	var observar := func() -> void:
		observados.cantidad += 1
		observados.consistentes = observados.consistentes and monedero.saldo==15 and bolsa.cantidad(ID)==2 and puesto.existencias[ID]==2
		observados.reentrada = observados.reentrada or puesto.comprar(ID,bolsa,monedero)
	bolsa.cambiado.connect(observar)
	monedero.cambiado.connect(observar)
	puesto.cambiado.connect(observar)
	verificar(puesto.comprar(ID,bolsa,monedero),"compra una unidad")
	verificar(observados.cantidad==3 and observados.consistentes and not observados.reentrada,"señales ven transacción completa y bloquean reentrada")
	bolsa.cambiado.disconnect(observar)
	monedero.cambiado.disconnect(observar)
	puesto.cambiado.disconnect(observar)
	verificar(puesto.vender(ID,bolsa,monedero) and monedero.saldo==17 and bolsa.cantidad(ID)==1 and puesto.existencias[ID]==3,"venta entrega dos monedas, retira una unidad y devuelve stock")
	verificar(bolsa.consumir(ID) and not bolsa.reclamar("secreto",ID,1),"vender/usar conserva recibos de secretos")
	for i in 3:verificar(puesto.comprar(ID,bolsa,monedero),"compra hasta agotar stock %d"%i)
	verificar(puesto.existencias[ID]==0 and monedero.saldo==2 and bolsa.cantidad(ID)==3 and not puesto.comprar(ID,bolsa,monedero),"agotado no vuelve a cobrar ni entregar")
	var copia := EstadoTienda.new()
	copia.configurar(catalogo)
	copia.restaurar(puesto.a_diccionario())
	var otro := Monedero.new()
	otro.restaurar(monedero.a_diccionario())
	verificar(copia.existencias[ID]==0 and otro.saldo==2 and not otro.recibir(20,"encargo:prueba"),"stock agotado, saldo y recibo serializables")
	var datos := puesto.a_diccionario()
	datos.existencias[ID] = 99
	verificar(puesto.existencias[ID]==0,"serialización no comparte diccionario de existencias")
	for valor: Variant in [-1,1.5,"3",true,NAN,INF,2147483648.0]:
		otro.restaurar({"saldo":valor})
		copia.restaurar({"existencias":{ID:valor}})
		verificar(otro.saldo==0 and copia.existencias[ID]==0,"filtra saldo y stock inválidos: "+str(valor))
	otro.restaurar({})
	copia.restaurar({"existencias":true})
	verificar(copia.existencias[ID]==0,"un campo de stock malformado no repone mercadería")
	copia.restaurar({})
	verificar(otro.saldo==0 and otro.origenes.is_empty() and copia.existencias[ID]==3,"partida anterior: sin regalo de dinero, tienda nueva con existencias iniciales")
	monedero.restaurar({"saldo":Monedero.MAXIMO})
	verificar(not puesto.vender(ID,bolsa,monedero) and bolsa.cantidad(ID)==3,"tope de saldo rechaza venta sin retirar objeto")
	monedero.restaurar({"saldo":20})
	puesto.restaurar({})
	bolsa.restaurar({"propiedad":{ID:Monedero.MAXIMO}})
	verificar(not puesto.comprar(ID,bolsa,monedero) and monedero.saldo==20 and puesto.existencias[ID]==3,"tope de bolsa impide cobro parcial")
	puesto.restaurar({"existencias":{ID:Monedero.MAXIMO}})
	verificar(not puesto.vender(ID,bolsa,monedero) and monedero.saldo==20,"tope de stock impide venta parcial")
	catalogo.ofertas[0].precio_venta = 6
	verificar(not puesto.comprar(ID,bolsa,monedero) and not puesto.vender(ID,bolsa,monedero),"configuración inválida no permite arbitraje al editar precios")
	print("COMERCIO_FINAL: ",total," comprobaciones, ",fallos," fallos")
	quit(0 if fallos==0 else 1)
