extends Node2D

const VIDAS_MAX: int = 2

var activaciones: int = 0
var baterias: int = 0
var vidas: int = VIDAS_MAX
var terminado: bool = false

func _ready() -> void:
	for bateria: Area2D in [$BateriaA, $BateriaB, $BateriaA2]:
		bateria.body_entered.connect(_recoger_bateria.bind(bateria))

	$Dron.golpeado.connect(_on_dron_golpeado)
	_actualizar_marcador()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reiniciar"):
		get_tree().reload_current_scene()

func _on_sensor_body_entered(cuerpo: Node2D) -> void:
	if terminado or not cuerpo.is_in_group("jugador"):
		return
	if baterias >= 3:
		activaciones = 1
		$Puerta/Forma.set_deferred("disabled", true)
		$Puerta.hide()
		$Estado.text = "%s ha activado el sensor." % cuerpo.name
		_actualizar_marcador()

func _recoger_bateria(cuerpo: Node2D, bateria: Area2D) -> void:
	if terminado or not cuerpo.is_in_group("jugador"):
		return
	bateria.queue_free()
	baterias += 1
	$Estado.text = "Batería recogida."
	_actualizar_marcador()

func _on_salida_body_entered(cuerpo: Node2D) -> void:
	if terminado or not cuerpo.is_in_group("jugador"):
		return
	if baterias < 3:
		$Estado.text = "Te faltan monedas. Recógelas y vuelve a entrar."
		return
	terminado = true
	$Estado.text = "Entrega completada. Pulsa R para repetir."

func _on_dron_golpeado() -> void:
	if terminado:
		return
	vidas -= 1
	_actualizar_marcador()
	if vidas <= 0:
		terminado = true
		$Jugador.set_physics_process(false)
		$Jugador.hide()
		$Dron.set_physics_process(false)
		$Estado.text = "Te has quedado sin vidas. Pulsa R para reiniciar."
	else:
		$Estado.text = "¡El dron te ha golpeado! Te queda %d vida." % vidas

func _actualizar_marcador() -> void:
	$Marcador.text = "Monedas %d/3     ·     Activaciones %d     ·     Vidas %d/%d" % [baterias, activaciones, vidas, VIDAS_MAX]
