
extends Area2D

@export var speed: float = 600.0

func _ready():
	area_entered.connect(_on_area_entered)

func _process(delta):

	position.y -= speed * delta

	# Eliminar proyectil fuera de pantalla
	if global_position.y < -30:
		queue_free()

func _on_area_entered(area):

	if area.is_in_group("enemies"):

		area.take_damage()

		queue_free()
