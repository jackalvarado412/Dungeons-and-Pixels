extends Area2D
@export_file("*.tscn") var escena_destino: String
@export var punto_destino: String
@export var activar_automaticamente: bool = true
var puede_teletransportar := true
func _ready() -> void:
	body_entered.connect(_on_body_entered)
func _on_body_entered(body: Node2D) -> void:
	if not activar_automaticamente:
		return
	if body.is_in_group("Jugador"):
		_teletransportar()
func _teletransportar() -> void:
	if not puede_teletransportar:
		return
	puede_teletransportar = false
	GameState.escena_destino = escena_destino
	GameState.punto_destino = punto_destino
	get_tree().change_scene_to_file(escena_destino)
