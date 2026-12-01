class_name CatalogoTienda
extends Resource
## Nombre del puesto en la interfaz.
@export var nombre := "Tienda"
## Mercadería y precios, independientes del modelo del habitante.
@export var ofertas: Array[OfertaTienda] = []
## Entrega que habilita el servicio; vacío permite un puesto sin requisito narrativo.
@export var encargo_requerido: Encargo
