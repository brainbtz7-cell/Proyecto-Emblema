class_name Monedero
extends RefCounted
signal cambiado
const MAXIMO := 2147483647
var reglas: ReglasEconomia = preload("res://nucleo/comercio/economia_prueba.tres")
var saldo := 0
var origenes: Dictionary[String,bool] = {}

func puede_recibir(cantidad: int) -> bool:
	return cantidad>0 and cantidad<=MAXIMO-saldo

func recibir(cantidad: int, origen := "", notificar := true) -> bool:
	if not puede_recibir(cantidad) or (not origen.is_empty() and origenes.has(origen)):return false
	saldo += cantidad
	if not origen.is_empty():origenes[origen] = true
	if notificar:cambiado.emit()
	return true

func gastar(cantidad: int, notificar := true) -> bool:
	if cantidad<=0 or saldo<cantidad:return false
	saldo -= cantidad
	if notificar:cambiado.emit()
	return true

func a_diccionario() -> Dictionary:
	return {"saldo":saldo,"origenes":origenes.keys()}

func restaurar(datos: Dictionary) -> void:
	saldo = 0
	origenes.clear()
	var valor: Variant = datos.get("saldo",0)
	if (valor is int or valor is float) and is_finite(float(valor)) and valor>=0 and valor<=MAXIMO and valor==int(valor):saldo = int(valor)
	var recibos: Variant = datos.get("origenes",[])
	if recibos is Array:
		for origen: Variant in recibos:
			if origen is String and not origen.is_empty():origenes[origen] = true
	cambiado.emit()
