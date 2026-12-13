extends Area2D

const BrilloRecolectable = preload("res://Scripts/Inventario/BrilloRecolectable.gd")

@export var valor: int = 1

var jugador_en_rango: bool = false
var efecto_brillo: Node

@onready var indicacion: Label = $Label


func _ready() -> void:
	if GameState.recolectable_ya_recogido(self):
		monitoring = false
		monitorable = false
		queue_free()
		return

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

	efecto_brillo = BrilloRecolectable.new()
	add_child(efecto_brillo)
	efecto_brillo.configurar($Sprite2D)

	indicacion.text = "[E] Recoger"
	indicacion.hide()


func _process(_delta: float) -> void:
	if jugador_en_rango and Input.is_action_just_pressed("Accion"):
		GameState.registrar_recolectable(self)
		GameState.agregar_monedas(valor)
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Jugador"):
		jugador_en_rango = true
		if is_instance_valid(efecto_brillo):
			efecto_brillo.set_en_rango(true)
		indicacion.show()


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Jugador"):
		jugador_en_rango = false
		if is_instance_valid(efecto_brillo):
			efecto_brillo.set_en_rango(false)
		indicacion.hide()
