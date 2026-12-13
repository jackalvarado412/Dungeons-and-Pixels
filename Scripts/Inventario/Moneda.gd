extends Area2D
const BrilloRecolectable = preload("res://Scripts/Inventario/BrilloRecolectable.gd")
@export var valor: int = 1
var jugador_en_rango: bool = false
var efecto_brillo: Node
@onready var indicacion: Label = $Label
func _ready() -> void:
	print("========== MONEDA ==========")
	var escena = get_tree().current_scene
	if escena:
		print("Escena: ", escena.scene_file_path)
		print("Ruta de moneda: ", escena.get_path_to(self))
	print("Registro: ", GameState.objetos_recogidos)
	var ya_recogida: bool = GameState.recolectable_ya_recogido(self)
	print("¿Ya fue recogida?: ", ya_recogida)
	if ya_recogida:
		print("MONEDA ELIMINADA POR EL REGISTRO")
		monitoring = false
		monitorable = false
		queue_free()
		return
	print("MONEDA DISPONIBLE PARA MOSTRARSE")
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)
	efecto_brillo = BrilloRecolectable.new()
	add_child(efecto_brillo)
	efecto_brillo.configurar($Sprite2D)
	indicacion.text = "[E] Recoger"
	indicacion.hide()
	print("Sprite visible: ", $Sprite2D.visible)
	print("Textura: ", $Sprite2D.texture)
func _process(_delta: float) -> void:
	if jugador_en_rango and Input.is_action_just_pressed("Accion"):
		GameState.registrar_recolectable(self)
		GameState.agregar_monedas(valor)
	queue_free()
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Jugador"):
		jugador_en_rango = true
		efecto_brillo.set_en_rango(true)
		indicacion.show()
func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Jugador"):
		jugador_en_rango = false
		if is_instance_valid(efecto_brillo):
			efecto_brillo.set_en_rango(false)
		indicacion.hide()
