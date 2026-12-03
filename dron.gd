extends CharacterBody2D

signal golpeado

@export var rapidez: float = 200.0
## Zona por la que patrulla (x, y, ancho, alto). Ajústala en el Inspector.
@export var area_movimiento: Rect2 = Rect2(60, 190, 700, 360)
@export var tiempo_invulnerable: float = 1.0

var objetivo: Vector2
var puede_golpear: bool = true

func _ready() -> void:
	_nuevo_objetivo()

func _physics_process(_delta: float) -> void:
	velocity = global_position.direction_to(objetivo) * rapidez
	move_and_slide()

	if global_position.distance_to(objetivo) < 8.0 or get_slide_collision_count() > 0:
		_nuevo_objetivo()

	if puede_golpear:
		for cuerpo in $Zona.get_overlapping_bodies():
			if cuerpo.is_in_group("jugador"):
				_golpear()
				break

func _nuevo_objetivo() -> void:
	objetivo = Vector2(
		randf_range(area_movimiento.position.x, area_movimiento.end.x),
		randf_range(area_movimiento.position.y, area_movimiento.end.y)
	)

func _golpear() -> void:
	puede_golpear = false
	golpeado.emit()
	await get_tree().create_timer(tiempo_invulnerable).timeout
	puede_golpear = true
