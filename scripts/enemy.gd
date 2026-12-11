
extends Area2D

@export var speed: float = 100.0
@export var health: int = 1

var player: Node2D

func _ready():

	add_to_group("enemies")

	player = get_tree().get_first_node_in_group("player")

	body_entered.connect(_on_body_entered)

func _process(delta):

	if not is_instance_valid(player):
		return

	# Dirigirse hacia la posición del jugador
	var direction = (player.global_position - global_position).normalized()

	global_position += direction * speed * delta

	# Eliminar enemigo si sale de la pantalla
	var screen_size = get_viewport_rect().size

	if global_position.y > screen_size.y + 60:
		queue_free()

func take_damage():

	health -= 1

	if health <= 0:
		queue_free()

func _on_body_entered(body):

	if body.is_in_group("player"):

		body.take_damage()

		queue_free()
