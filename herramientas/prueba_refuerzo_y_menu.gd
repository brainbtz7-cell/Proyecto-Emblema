extends SceneTree
## Datos y navegación de la interfaz habitual, sin cargar el mundo ni abrir ventanas.
var controles:=0
var fallos:=0
func _initialize() -> void:correr.call_deferred()
func verificar(valor: bool,texto: String) -> void:
	controles+=1
	if not valor:fallos+=1
	print("REFUERZO_MENU: ",texto," = ",valor)
func correr() -> void:
	root.get_node("Guardado").automatico=false
	var cantidad:=0
	for archivo in DirAccess.get_files_at("res://nucleo/combate"):
		if not archivo.ends_with(".tres"):continue
		var recurso: Resource=load("res://nucleo/combate/"+archivo)
		if recurso is FichaRival and recurso.nivel==2:
			cantidad+=1
			verificar(recurso.salud>=22 and recurso.salud<=28,"PV N2 en rango: "+recurso.nombre)
	verificar(cantidad==10,"se revisaron las diez fichas rivales de nivel 2")
	var profeta: Resource=load("res://nucleo/combate/profeta_prueba.tres")
	verificar(profeta.nivel==3 and profeta.salud==34,"Profeta de N3 y 34 PV")
	var interfaz:=root.get_node("Interfaz")
	interfaz.establecer_en_menu_principal(false)
	interfaz._actualizar_hud()
	verificar(not interfaz.get_node("Atajos").visible,"HUD sin botones de inventario, mapa, diario y pausa")
	verificar(not interfaz.has_node("CompaneroDelDomadorHUD"),"sin cartel de Whiskerwolf")
	var menu: Control=interfaz._pausa
	var columna:=menu.get_node("Caja/Columna/Cuerpo/Menu")
	verificar(columna.has_node("Inventario") and columna.has_node("Mapa"),"accesos trasladados al menú de Tab")
	verificar(columna.get_node("Partida").text=="Pausa" and columna.has_node("Diario") and not columna.has_node("Tab"),"Pausa y Diario sin una opción Tab redundante")
	var mapas: Array[int]=[]
	interfaz.solicitar_mapa.connect(func() -> void:mapas.append(1))
	interfaz._ultimo_cierre=-100000
	interfaz._abrir_pausa(0)
	columna.get_node("Mapa").pressed.emit()
	verificar(mapas.size()==1 and not menu.visible and not paused,"Mapa desde Tab sale del menú sin atascar pausa")
	print("REFUERZO_MENU_FINAL controles=",controles," fallos=",fallos)
	quit(fallos)
