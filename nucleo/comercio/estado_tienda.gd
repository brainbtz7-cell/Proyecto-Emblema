class_name EstadoTienda
extends RefCounted
## Transacciones de una unidad: saldo, bolsa y stock cambian antes de notificar.
signal cambiado
var ofertas: Dictionary[String,OfertaTienda] = {}
var existencias: Dictionary[String,int] = {}
var _operando := false

func configurar(catalogo: CatalogoTienda) -> void:
	ofertas.clear()
	existencias.clear()
	if catalogo == null:return
	for oferta: OfertaTienda in catalogo.ofertas:
		if oferta==null or not oferta.valida() or ofertas.has(oferta.objeto.id):continue
		ofertas[oferta.objeto.id] = oferta
		existencias[oferta.objeto.id] = oferta.existencias_iniciales

func motivo_compra(id: String, bolsa: BolsaConsumibles, monedero: Monedero) -> String:
	if _operando:return "La operación está en curso."
	if not ofertas.has(id) or not ofertas[id].valida() or not bolsa.catalogo.has(id):return "Este objeto no está a la venta."
	if existencias.get(id,0)<=0:return "Sin existencias."
	if monedero.saldo<ofertas[id].precio_compra:return "No te alcanzan las monedas."
	if not bolsa.puede_recibir(id,1):return "No podés llevar más unidades de este objeto."
	return ""

func motivo_venta(id: String, bolsa: BolsaConsumibles, monedero: Monedero) -> String:
	if _operando:return "La operación está en curso."
	if not ofertas.has(id) or not ofertas[id].valida() or not bolsa.catalogo.has(id):return "El mercader no compra este objeto."
	if ofertas[id].precio_venta<=0:return "Este objeto no se puede vender."
	if bolsa.cantidad(id)<=0:return "No llevás este objeto."
	if existencias.get(id,0)>=Monedero.MAXIMO:return "El puesto no puede recibir más unidades."
	if not monedero.puede_recibir(ofertas[id].precio_venta):return "No podés recibir más monedas."
	return ""

func comprar(id: String, bolsa: BolsaConsumibles, monedero: Monedero) -> bool:
	if not motivo_compra(id,bolsa,monedero).is_empty():return false
	_operando = true
	monedero.gastar(ofertas[id].precio_compra,false)
	bolsa.recibir(id,1,false)
	existencias[id] -= 1
	_notificar(bolsa,monedero)
	return true

func vender(id: String, bolsa: BolsaConsumibles, monedero: Monedero) -> bool:
	if not motivo_venta(id,bolsa,monedero).is_empty():return false
	_operando = true
	bolsa.retirar(id,1,false)
	monedero.recibir(ofertas[id].precio_venta,"",false)
	existencias[id] += 1
	_notificar(bolsa,monedero)
	return true

func _notificar(bolsa: BolsaConsumibles, monedero: Monedero) -> void:
	bolsa.cambiado.emit()
	monedero.cambiado.emit()
	cambiado.emit()
	_operando = false

func a_diccionario() -> Dictionary:
	return {"existencias":existencias.duplicate()}

func restaurar(datos: Dictionary) -> void:
	var guardadas: Variant = datos.get("existencias",{})
	for id: String in ofertas:
		if not guardadas is Dictionary:
			existencias[id] = 0
			continue
		if not guardadas.has(id):
			existencias[id] = ofertas[id].existencias_iniciales
			continue
		var valor: Variant = guardadas[id]
		existencias[id] = 0
		if (valor is int or valor is float) and is_finite(float(valor)) and valor>=0 and valor<=Monedero.MAXIMO and valor==int(valor):existencias[id] = int(valor)
	cambiado.emit()
