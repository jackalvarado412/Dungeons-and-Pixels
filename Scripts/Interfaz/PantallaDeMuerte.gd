extends CanvasLayer

const AUDIOS_MUERTE := [
	preload("res://Sonido/Cache.mp3"),
	preload("res://Sonido/Fierro.mp3"),
	preload("res://Sonido/Piratas.mp3"),
	preload("res://Sonido/Reiniciar un segundo.mp3")
]
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$Control/ZonaBotones.hide()
	await get_tree().create_timer(1.0).timeout
	$Control/ZonaBotones.show()
	var reproductor := get_node_or_null("AudioStreamPlayer2D")
	if reproductor:
		reproductor.stream = AUDIOS_MUERTE.pick_random()
		reproductor.volume_db = 0.0
		reproductor.play()
		print("🔊 Reproduciendo audio de muerte: ", reproductor.stream.resource_path)
	else:
		print("❌ No se encontró el nodo AudioStreamPlayer2D")
func _on_reanudar_pressed() -> void:
	if not GameState.restaurar_checkpoint():
		push_error("No se pudo restaurar el checkpoint.")
		return
	get_tree().paused = false
	var resultado = get_tree().change_scene_to_file(
		GameState.checkpoint_escena
	)
	if resultado != OK:
		push_error("No se pudo cargar la escena del checkpoint.")
func _on_volver_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Escenas/Interfaz/Menus/menu_principal.tscn")
