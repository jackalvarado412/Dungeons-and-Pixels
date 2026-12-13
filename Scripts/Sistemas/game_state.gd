extends Node
signal inventario_cambiado
var escena_destino: String = ""
var punto_destino: String = ""
var nivel_reparado: bool = false
var vida_maxima: int = 100
var vida_actual: int = 100
var pociones: int = 0
signal monedas_cambiaron
signal mejoras_cambiaron
const CHECKPOINT_TUTORIAL := "res://Escenas/Nivel 1/Mundos corruptos/Tutorial.tscn"

const CHECKPOINT_NIVEL_1 := "res://Escenas/Nivel 1/Mundos corruptos/mundo.tscn"

const CHECKPOINT_NIVEL_2 := "res://Escenas/Nivel 2/Mundos normales/Derecha a color.tscn"
var monedas: int = 0

# Mejoras permanentes de Claud. Los precios aumentan por nivel.
const MEJORAS_CLAUD := {
	"vida": {"precio": 20, "incremento": 10, "max_nivel": 5},
	"danio": {"precio": 30, "incremento": 5, "max_nivel": 5},
	"velocidad": {"precio": 25, "incremento": 10, "max_nivel": 5}
}

var niveles_mejoras: Dictionary = {
	"vida": 0,
	"danio": 0,
	"velocidad": 0
}
var bono_danio: int = 0
var bono_velocidad: int = 0

# Progreso del encuentro con Claud durante la partida.
var claud_invitacion_mostrada: bool = false
var claud_presentacion_hecha: bool = false
var claud_conversacion: int = 1

# Registro persistente de enemigos derrotados durante la partida.
# La clave combina la escena y la ruta del nodo para distinguir enemigos.
var enemigos_derrotados: Dictionary = {}
# Registro persistente de objetos recogidos.
var objetos_recogidos: Dictionary = {}
# Datos del último checkpoint.
var checkpoint_escena: String = ""
var checkpoint_marcador: String = ""
var datos_checkpoint: Dictionary = {}
func _clave_enemigo(enemigo: Node) -> String:
	var escena_actual: Node = enemigo.owner
	if escena_actual == null:
		escena_actual = get_tree().current_scene
	if escena_actual == null or escena_actual.scene_file_path.is_empty():
		return ""
	return escena_actual.scene_file_path + "::" + str(escena_actual.get_path_to(enemigo))


func enemigo_ya_derrotado(enemigo: Node) -> bool:
	var clave := _clave_enemigo(enemigo)
	return not clave.is_empty() and enemigos_derrotados.has(clave)
func guardar_checkpoint(ruta_escena: String, marcador: String) -> void:
	checkpoint_escena = ruta_escena
	checkpoint_marcador = marcador
	datos_checkpoint = {
		"vida_maxima": vida_maxima,
		"vida_actual": vida_actual,
		"pociones": pociones,
		"monedas": monedas,
		"slots_inventario": slots_inventario.duplicate(true),
		"niveles_mejoras": niveles_mejoras.duplicate(true),
		"bono_danio": bono_danio,
		"bono_velocidad": bono_velocidad,
		"enemigos_derrotados": enemigos_derrotados.duplicate(true),
		"objetos_recogidos": objetos_recogidos.duplicate(true),
		"nivel_reparado": nivel_reparado,
		"claud_invitacion_mostrada": claud_invitacion_mostrada,
		"claud_presentacion_hecha": claud_presentacion_hecha,
	"claud_conversacion": claud_conversacion
	}
	print("CHECKPOINT GUARDADO: ", checkpoint_escena, " / ", checkpoint_marcador)
func restaurar_checkpoint() -> bool:
	if checkpoint_escena.is_empty() or datos_checkpoint.is_empty():
		push_error("No existe un checkpoint guardado.")
		return false
	vida_maxima = int(datos_checkpoint["vida_maxima"])
	vida_actual = int(datos_checkpoint["vida_actual"])
	pociones = int(datos_checkpoint["pociones"])
	monedas = int(datos_checkpoint["monedas"])
	slots_inventario = datos_checkpoint["slots_inventario"].duplicate(true)
	if slots_inventario.size() < MAX_SLOTS:
		slots_inventario.resize(MAX_SLOTS)
		niveles_mejoras = datos_checkpoint["niveles_mejoras"].duplicate(true)
	bono_danio = int(datos_checkpoint["bono_danio"])
	bono_velocidad = int(datos_checkpoint["bono_velocidad"])
	enemigos_derrotados = datos_checkpoint["enemigos_derrotados"].duplicate(true)
	objetos_recogidos = datos_checkpoint["objetos_recogidos"].duplicate(true)
	nivel_reparado = bool(datos_checkpoint["nivel_reparado"])
	claud_invitacion_mostrada = bool(datos_checkpoint["claud_invitacion_mostrada"])
	claud_presentacion_hecha = bool(datos_checkpoint["claud_presentacion_hecha"])
	claud_conversacion = int(datos_checkpoint["claud_conversacion"])
	# Preparar la transición hacia el checkpoint.
	escena_destino = checkpoint_escena
	punto_destino = checkpoint_marcador
	# Actualizar las interfaces que escuchan estos cambios.
	monedas_cambiaron.emit()
	inventario_cambiado.emit()
	mejoras_cambiaron.emit()
	print("CHECKPOINT RESTAURADO: ", checkpoint_escena)
	return true
func registrar_enemigo_derrotado(enemigo: Node) -> void:
	var clave := _clave_enemigo(enemigo)
	if clave.is_empty():
		return
	enemigos_derrotados[clave] = true

func _clave_recolectable(objeto: Node) -> String:
	var escena := get_tree().current_scene
	if escena == null or escena.scene_file_path.is_empty():
		return ""
	return escena.scene_file_path + "::" + str(
		escena.get_path_to(objeto)
	)
func recolectable_ya_recogido(objeto: Node) -> bool:
	var clave := _clave_recolectable(objeto)
	return not clave.is_empty() and objetos_recogidos.has(clave)
func registrar_recolectable(objeto: Node) -> void:
	var clave := _clave_recolectable(objeto)
	if clave.is_empty():
		push_warning("No se pudo identificar el objeto recogido.")
		return
		objetos_recogidos[clave] = true
	
func obtener_precio_mejora(tipo: String) -> int:
	if not MEJORAS_CLAUD.has(tipo):
		return -1
	var configuracion: Dictionary = MEJORAS_CLAUD[tipo]
	var nivel: int = int(niveles_mejoras.get(tipo, 0))
	if nivel >= int(configuracion["max_nivel"]):
		return -1
	return int(configuracion["precio"]) * (nivel + 1)


func comprar_mejora(tipo: String) -> bool:
	var precio := obtener_precio_mejora(tipo)
	if precio < 0 or monedas < precio:
		return false

	var configuracion: Dictionary = MEJORAS_CLAUD[tipo]
	monedas -= precio
	niveles_mejoras[tipo] = int(niveles_mejoras.get(tipo, 0)) + 1

	match tipo:
		"vida":
			vida_maxima += int(configuracion["incremento"])
			vida_actual = min(vida_actual + int(configuracion["incremento"]), vida_maxima)
		"danio":
			bono_danio += int(configuracion["incremento"])
		"velocidad":
			bono_velocidad += int(configuracion["incremento"])

	monedas_cambiaron.emit()
	mejoras_cambiaron.emit()

	var jugador = get_tree().get_first_node_in_group("Jugador")
	if is_instance_valid(jugador) and jugador.has_method("aplicar_mejoras_game_state"):
		jugador.aplicar_mejoras_game_state()

	print("Mejora comprada: ", tipo, " | monedas restantes: ", monedas)
	return true
func agregar_monedas(cantidad: int = 1) -> void:
	if cantidad <= 0:
		return
	monedas += cantidad
	monedas_cambiaron.emit()
	print("Monedas actuales: ", monedas)
const MAX_SLOTS := 4
var slots_inventario: Array = []
const MAPAS_NORMALES := {
	"res://Escenas/Nivel 1/Mundos corruptos/mundo.tscn": "res://Escenas/Nivel 1/Mundos normales/mundo_normal.tscn",
	"res://Escenas/Nivel 1/Mundos corruptos/cueva_interior.tscn": "res://Escenas/Nivel 1/Mundos normales/Cueva interior color.tscn",
	"res://Escenas/Nivel 1/Mundos corruptos/Nivel 1 derecha.tscn": "res://Escenas/Nivel 2/Mundos normales/Derecha a color.tscn",
	"res://Escenas/Nivel 1/Mundos corruptos/nivel_1_izquierda.tscn": "res://Escenas/Nivel 1/Mundos normales/izquierda colores.tscn",
	"res://Escenas/Nivel 1/Mundos corruptos/arriba.tscn": "res://Escenas/Nivel 1/Mundos normales/arriba a color.tscn"
}

func _ready() -> void:
	get_tree().scene_changed.connect(_al_cambiar_escena)
	inicializar_inventario()
	

func inicializar_inventario() -> void:
	if slots_inventario.size() < MAX_SLOTS:
		slots_inventario.resize(MAX_SLOTS)
		slots_inventario.fill(null)

func iniciar_partida() -> void:
	monedas = 0
	nivel_reparado = false
	vida_maxima = 100
	vida_actual = vida_maxima
	pociones = 0
	bono_danio = 0
	bono_velocidad = 0
	niveles_mejoras = {"vida": 0, "danio": 0, "velocidad": 0}
	claud_invitacion_mostrada = false
	claud_presentacion_hecha = false
	claud_conversacion = 1
	enemigos_derrotados.clear()
	objetos_recogidos.clear()
	inicializar_inventario()
	slots_inventario.fill(null)
	monedas_cambiaron.emit()
	mejoras_cambiaron.emit()
	# Checkpoint inicial: comienzo del tutorial.
	guardar_checkpoint(CHECKPOINT_TUTORIAL, "")

func agregar_item(nombre: String, icono: Texture2D, cantidad: int = 1, apilable: bool = true) -> bool:
	if icono == null:
		push_warning("El objeto no tiene un icono asignado: " + nombre)
		return false

	if apilable:
		for i in range(MAX_SLOTS):
			if slots_inventario[i] != null and slots_inventario[i]["nombre"] == nombre:
				slots_inventario[i]["cantidad"] += cantidad
				inventario_cambiado.emit()
				return true

	for i in range(MAX_SLOTS):
		if slots_inventario[i] == null:
			slots_inventario[i] = {
				"nombre": nombre,
				"icono": icono,
				"cantidad": cantidad
			}
			inventario_cambiado.emit()
			return true

	return false

func usar_item_en_slot(indice: int) -> void:
	if indice < 0 or indice >= MAX_SLOTS:
		return

	var item = slots_inventario[indice]

	if item == null:
		return

	var jugador = get_tree().get_first_node_in_group("Jugador")

	if jugador == null:
		return

	match item["nombre"]:

		"Memoria_RAM":
			jugador.activar_velocidad_doble(20.0)
			jugador.curar(10)

		"Disco_Duro":
			if jugador.vida >= jugador.vida_maxima:
				return
			jugador.curar(25)

		"Pocion":
			if jugador.vida >= jugador.vida_maxima:
				return
			jugador.curar(25)
			pociones = max(pociones - 1, 0)

		_:
			return

	item["cantidad"] -= 1

	if item["cantidad"] <= 0:
		slots_inventario[indice] = null

	inventario_cambiado.emit()

func derrotar_jefe() -> void:
	if nivel_reparado:
		return
	nivel_reparado = true
	reparar_mapa_actual()

func _al_cambiar_escena() -> void:
	if escena_destino.is_empty():
		return
	var marcador_entrada := punto_destino
	await get_tree().process_frame
	var escena_actual = get_tree().current_scene
	if escena_actual == null:
		return
	# Si hay un marcador, colocar al jugador en él.
	 # Buscar el marcador de entrada.
	var marcador: Node2D = null
	if not marcador_entrada.is_empty():
		marcador = escena_actual.find_child(
			marcador_entrada,
			true,
			false
		) as Node2D
		if marcador == null:
			push_warning("No se encontró el marcador: " + marcador_entrada)
			escena_destino = ""
			punto_destino = ""
			return
		var jugadores = get_tree().get_nodes_in_group("Jugador")
		if jugadores.is_empty():
			push_warning("No se encontró al jugador.")
			escena_destino = ""
			punto_destino = ""
			return
		jugadores[0].global_position = marcador.global_position
	# Limpiar datos de transición.
	escena_destino = ""
	punto_destino = ""
	# Conservar el comportamiento existente de reparación del mundo.
	 # Conservar el comportamiento existente de reparación del mundo.
	if nivel_reparado:
		reparar_mapa_actual()
	# Obtener la ruta de la escena actual.
	var ruta_actual: String = escena_actual.scene_file_path
	# CHECKPOINT 1: entrada al nivel 1 después del tutorial.
	if ruta_actual == CHECKPOINT_NIVEL_1 and marcador_entrada == "PuntoInicio":
		guardar_checkpoint(CHECKPOINT_NIVEL_1, "PuntoInicio")
	# CHECKPOINT 2: entrada al nivel 2 después del jefe.
	elif ruta_actual == CHECKPOINT_NIVEL_2 and marcador_entrada == "Nivel2":
		guardar_checkpoint(CHECKPOINT_NIVEL_2, "Nivel2")

func reparar_mapa_actual() -> void:
	var escena := get_tree().current_scene
	if escena == null:
		return
	var ruta_color: String = MAPAS_NORMALES.get(escena.scene_file_path, "")
	if ruta_color.is_empty():
		push_warning("No hay una versión a color configurada para: " + escena.scene_file_path)
		return
	var escena_color: PackedScene = load(ruta_color)
	if escena_color == null:
		push_error("No se pudo cargar el mapa reparado: " + ruta_color)
		return
	var instancia_color := escena_color.instantiate()
	var mapa_nuevo := _buscar_tilemap(instancia_color)
	var mapa_actual := _buscar_tilemap(escena)
	if mapa_nuevo == null or mapa_actual == null:
		push_error("No se encontró un TileMap en la escena actual o en su versión a color.")
		instancia_color.queue_free()
		return
	var padre := mapa_actual.get_parent()
	var indice := mapa_actual.get_index()
	var transformacion := mapa_actual.transform
	var nombre_mapa := mapa_actual.name
	instancia_color.remove_child(mapa_nuevo)
	mapa_nuevo.name = nombre_mapa
	mapa_nuevo.transform = transformacion
	padre.add_child(mapa_nuevo)
	padre.move_child(mapa_nuevo, indice)
	mapa_actual.queue_free()
	instancia_color.queue_free()

func _buscar_tilemap(nodo: Node) -> TileMap:
	if nodo is TileMap:
		return nodo
	for hijo in nodo.get_children():
		var encontrado := _buscar_tilemap(hijo)
		if encontrado != null:
			return encontrado
	return null
