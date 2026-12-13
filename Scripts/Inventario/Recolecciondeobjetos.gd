extends Area2D

const BrilloRecolectable = preload("res://Scripts/Inventario/BrilloRecolectable.gd")

@export var item_id: String = "Memoria_RAM"
@export var cantidad: int = 1
@export var icono: Texture2D

var jugador_en_rango: Node2D = null
var efecto_brillo: Node

@onready var indicacion: Label = get_node_or_null("Label")


func _ready() -> void:
	# Comprobar si ya fue recogido anteriormente.
	if GameState.recolectable_ya_recogido(self):
		monitoring = false
		monitorable = false
		queue_free()
		return
	# Conectar señales.
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)
	# Crear el controlador visual.
	efecto_brillo = BrilloRecolectable.new()
	add_child(efecto_brillo)
	efecto_brillo.configurar($Sprite2D)
	# Configurar indicación.
	if indicacion:
		indicacion.text = "[E] Recoger"
		indicacion.hide()


func _process(_delta: float) -> void:
	if jugador_en_rango == null:
		return

	if Input.is_action_just_pressed("Accion"):
		var textura = icono

		if textura == null:
			textura = $Sprite2D.texture

		if textura == null:
			push_error("El objeto no tiene una textura asignada: " + item_id)
			return

		if GameState.agregar_item(item_id, textura, cantidad):
			GameState.registrar_recolectable(self)
			print("Recogiste: ", item_id)
			queue_free()
		else:
			print("No se pudo agregar el objeto. ¿Inventario lleno?")


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Jugador"):
		jugador_en_rango = body
		if is_instance_valid(efecto_brillo):
			efecto_brillo.set_en_rango(true)
		if indicacion:
			indicacion.show()


func _on_body_exited(body: Node2D) -> void:
	if body == jugador_en_rango:
		jugador_en_rango = null
		if is_instance_valid(efecto_brillo):
			efecto_brillo.set_en_rango(false)
		if indicacion:
			indicacion.hide()
