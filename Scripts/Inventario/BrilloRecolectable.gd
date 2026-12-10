extends Node

const SHADER_BRILLO = preload("res://Scripts/Inventario/brillo_recolectable.gdshader")

var sprite_original: Sprite2D
var sprite_brillo: Sprite2D
var material_brillo: ShaderMaterial
var animacion: Tween


func configurar(sprite: Sprite2D) -> void:
	sprite_original = sprite

	sprite_brillo = Sprite2D.new()
	sprite_brillo.name = "SpriteBrillo"

	sprite_brillo.texture = sprite.texture
	sprite_brillo.position = sprite.position
	sprite_brillo.scale = sprite.scale * 1.18
	sprite_brillo.centered = sprite.centered
	sprite_brillo.offset = sprite.offset
	sprite_brillo.flip_h = sprite.flip_h
	sprite_brillo.flip_v = sprite.flip_v
	sprite_brillo.z_index = sprite.z_index + 1

	material_brillo = ShaderMaterial.new()
	material_brillo.shader = SHADER_BRILLO

	sprite_brillo.material = material_brillo

	get_parent().add_child(sprite_brillo)

	iniciar_pulso()


func iniciar_pulso() -> void:
	if animacion and animacion.is_running():
		animacion.kill()

	material_brillo.set_shader_parameter("glow_strength", 0.20)

	animacion = create_tween()
	animacion.set_loops()

	animacion.tween_method(
		cambiar_intensidad,
		0.20,
		0.55,
		0.9
	).set_trans(Tween.TRANS_SINE)

	animacion.tween_method(
		cambiar_intensidad,
		0.55,
		0.20,
		0.9
	).set_trans(Tween.TRANS_SINE)


func cambiar_intensidad(valor: float) -> void:
	material_brillo.set_shader_parameter(
		"glow_strength",
		valor
	)


func set_en_rango(en_rango: bool) -> void:
	if en_rango:
		if animacion and animacion.is_running():
			animacion.kill()

		cambiar_intensidad(1.0)

	else:
		iniciar_pulso()
