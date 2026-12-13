extends Node

const SHADER_ALERTA := preload("res://Scripts/Personajes/Enemigos/alerta_ataque_rojo.gdshader")
const ESCALA_ALERTA: float = 1.18

var sprite_original: AnimatedSprite2D
var sprite_alerta: Sprite2D
var material_alerta: ShaderMaterial
var tween_danio: Tween
var alpha_original: float = 1.0


func configurar(sprite: AnimatedSprite2D, mostrar_alerta: bool = true) -> void:
	sprite_original = sprite
	alpha_original = sprite.modulate.a

	if not mostrar_alerta:
		return

	if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(sprite.animation):
		push_warning("El enemigo no tiene una animación válida para el aviso de ataque.")
		return

	sprite_alerta = Sprite2D.new()
	sprite_alerta.name = "ContornoAlertaAtaque"
	sprite_alerta.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	sprite_alerta.position = sprite.position
	sprite_alerta.rotation = sprite.rotation
	sprite_alerta.scale = sprite.scale * ESCALA_ALERTA
	sprite_alerta.centered = sprite.centered
	sprite_alerta.offset = sprite.offset
	sprite_alerta.flip_h = sprite.flip_h
	sprite_alerta.flip_v = sprite.flip_v
	sprite_alerta.z_index = sprite.z_index + 1
	sprite_alerta.texture_filter = sprite.texture_filter
	sprite_alerta.modulate.a = sprite.modulate.a

	material_alerta = ShaderMaterial.new()
	material_alerta.shader = SHADER_ALERTA
	sprite_alerta.material = material_alerta

	sprite.get_parent().add_child(sprite_alerta)
	set_nivel_carga(0)


func _process(_delta: float) -> void:
	if not is_instance_valid(sprite_original) or not is_instance_valid(sprite_alerta):
		return

	var frames := sprite_original.sprite_frames
	if frames == null or not frames.has_animation(sprite_original.animation):
		sprite_alerta.hide()
		return

	var cantidad_frames := frames.get_frame_count(sprite_original.animation)
	if cantidad_frames <= 0:
		sprite_alerta.hide()
		return

	var frame_actual := clampi(sprite_original.frame, 0, cantidad_frames - 1)
	sprite_alerta.texture = frames.get_frame_texture(sprite_original.animation, frame_actual)
	sprite_alerta.position = sprite_original.position
	sprite_alerta.rotation = sprite_original.rotation
	sprite_alerta.scale = sprite_original.scale * ESCALA_ALERTA
	sprite_alerta.centered = sprite_original.centered
	sprite_alerta.offset = sprite_original.offset
	sprite_alerta.flip_h = sprite_original.flip_h
	sprite_alerta.flip_v = sprite_original.flip_v
	sprite_alerta.z_index = sprite_original.z_index + 1
	sprite_alerta.visible = sprite_original.visible
	sprite_alerta.modulate.a = sprite_original.modulate.a


func set_nivel_carga(nivel: int) -> void:
	if not is_instance_valid(material_alerta):
		return

	var intensidades: Array[float] = [0.0, 0.30, 0.62, 1.0]
	var indice := clampi(nivel, 0, 3)
	material_alerta.set_shader_parameter("glow_strength", intensidades[indice])


func mostrar_danio() -> void:
	if not is_instance_valid(sprite_original):
		return

	if tween_danio and tween_danio.is_running():
		tween_danio.kill()

	sprite_original.modulate.a = alpha_original * 0.35
	if is_instance_valid(sprite_alerta):
		sprite_alerta.modulate.a = sprite_original.modulate.a

	tween_danio = create_tween()
	tween_danio.tween_interval(0.5)
	tween_danio.tween_callback(_restaurar_transparencia)


func _restaurar_transparencia() -> void:
	if is_instance_valid(sprite_original):
		sprite_original.modulate.a = alpha_original
	if is_instance_valid(sprite_alerta):
		sprite_alerta.modulate.a = alpha_original
