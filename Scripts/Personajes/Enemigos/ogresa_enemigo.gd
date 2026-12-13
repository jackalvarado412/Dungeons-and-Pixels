extends CharacterBody2D

const FeedbackEnemigo = preload("res://Scripts/Personajes/Enemigos/FeedbackEnemigo.gd")

@onready var timer_ataque: Timer = $"Tiempo ataque"
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# MOVIMIENTO
var speed = 120
var player_chase = false
var player = null

# VIDA
var vida := 50

# ATAQUE
var daño := 10
var puede_atacar := true
var preparando_ataque := false
var tiempo_carga_ataque: float = 0.0
var nivel_carga_ataque: int = 0
const DURACION_NIVEL_CARGA: float = 0.25
const COOLDOWN_ATAQUE: float = 2.5
const DISTANCIA_ATAQUE: float = 35.0

var feedback_visual: Node

# DETECTAR JUGADOR U OGRESA
var objetivos_en_rango: Array = []


func _ready() -> void:
	if GameState.enemigo_ya_derrotado(self):
		queue_free()
		return

	add_to_group("Enemigo")
	timer_ataque.one_shot = true
	timer_ataque.wait_time = COOLDOWN_ATAQUE

	feedback_visual = FeedbackEnemigo.new()
	add_child(feedback_visual)
	feedback_visual.call("configurar", sprite, true)

	call_deferred("actualizar_objetivo")


func _physics_process(delta: float) -> void:
	if preparando_ataque:
		_procesar_carga_ataque(delta)
	elif player_chase and is_instance_valid(player):
		var direccion = (player.global_position - global_position).normalized()
		velocity = direccion * speed
		move_and_slide()
		sprite.play("Movimiento")
	else:
		velocity = Vector2.ZERO

	if is_instance_valid(player) and not preparando_ataque:
		atacar_jugador()


func _on_detencion_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Jugador") or body.is_in_group("Ogresa"):
		if not body in objetivos_en_rango:
			objetivos_en_rango.append(body)
		actualizar_objetivo()


func _on_detencion_area_body_exited(body: Node2D) -> void:
	if body in objetivos_en_rango:
		objetivos_en_rango.erase(body)
	actualizar_objetivo()
	if not is_instance_valid(player):
		_cancelar_carga_ataque()


func actualizar_objetivo() -> void:
	player = null
	player_chase = false

	# Prioridad: jugador dentro del área de detección.
	for obj in objetivos_en_rango:
		if is_instance_valid(obj) and obj.is_in_group("Jugador") and not obj.is_in_group("Ogresa"):
			player = obj
			player_chase = true
			return

	# Si el jugador no está cerca, buscar a la Ogresa.
	var ogresa = get_tree().get_first_node_in_group("Ogresa")
	if is_instance_valid(ogresa):
		player = ogresa
		player_chase = true


# RECIBIR DAÑO
func recibir_daño(cantidad: int) -> void:
	if vida <= 0 or cantidad <= 0:
		return

	vida = max(vida - cantidad, 0)
	feedback_visual.call("mostrar_danio")
	print("Vida enemigo:", vida)

	if vida <= 0:
		GameState.registrar_enemigo_derrotado(self)
		GameState.agregar_monedas(1)
		print("¡Enemigo derrotado! +1 moneda")
		queue_free()


# ATAQUE AL OBJETIVO CON AVISO VISUAL EN TRES NIVELES
func atacar_jugador() -> void:
	if not is_instance_valid(player) or not puede_atacar or preparando_ataque:
		return

	if global_position.distance_to(player.global_position) < DISTANCIA_ATAQUE:
		preparando_ataque = true
		puede_atacar = false
		tiempo_carga_ataque = 0.0
		nivel_carga_ataque = 1
		velocity = Vector2.ZERO
		feedback_visual.call("set_nivel_carga", nivel_carga_ataque)


func _procesar_carga_ataque(delta: float) -> void:
	if not is_instance_valid(player) or global_position.distance_to(player.global_position) >= DISTANCIA_ATAQUE:
		_cancelar_carga_ataque()
		return

	tiempo_carga_ataque += delta

	if tiempo_carga_ataque >= DURACION_NIVEL_CARGA * 2.0 and nivel_carga_ataque < 3:
		nivel_carga_ataque = 3
		feedback_visual.call("set_nivel_carga", nivel_carga_ataque)
	elif tiempo_carga_ataque >= DURACION_NIVEL_CARGA and nivel_carga_ataque < 2:
		nivel_carga_ataque = 2
		feedback_visual.call("set_nivel_carga", nivel_carga_ataque)

	if tiempo_carga_ataque >= DURACION_NIVEL_CARGA * 3.0:
		feedback_visual.call("set_nivel_carga", 0)
		preparando_ataque = false
		nivel_carga_ataque = 0

		if is_instance_valid(player) and global_position.distance_to(player.global_position) < DISTANCIA_ATAQUE:
			if player.has_method("recibir_daño"):
				print("¡El enemigo golpeó al objetivo!")
				player.recibir_daño(daño)

		timer_ataque.start()


func _cancelar_carga_ataque() -> void:
	if preparando_ataque:
		preparando_ataque = false
		tiempo_carga_ataque = 0.0
		nivel_carga_ataque = 0
		puede_atacar = true
		feedback_visual.call("set_nivel_carga", 0)


func _on_tiempo_ataque_timeout() -> void:
	puede_atacar = true


func enemy() -> void:
	pass


func _on_area_2d_2_body_entered(body: Node2D) -> void:
	pass


func _on_area_2d_3_body_entered(body: Node2D) -> void:
	pass


func _on_area_2d_4_body_entered(body: Node2D) -> void:
	pass


func _on_area_2d_5_body_entered(body: Node2D) -> void:
	pass
