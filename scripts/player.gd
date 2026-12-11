
extends CharacterBody2D

@export var speed: float = 350.0
@export var bullet_scene: PackedScene

var lives: int = 3
var can_shoot: bool = true
var can_receive_damage: bool = true

var shoot_delay: float = 0.25
var damage_delay: float = 1.0

func _ready():
	add_to_group("player")

func _physics_process(delta):

	var direction = Vector2.ZERO

	direction.x = Input.get_axis("move_left", "move_right")
	direction.y = Input.get_axis("move_up", "move_down")

	direction = direction.normalized()

	velocity = direction * speed

	move_and_slide()

	# Limitar movimiento a la pantalla
	var screen_size = get_viewport_rect().size

	global_position.x = clamp(global_position.x, 30, screen_size.x - 30)
	global_position.y = clamp(global_position.y, 30, screen_size.y - 30)

	# Disparar
	if Input.is_action_pressed("shoot") and can_shoot:
		shoot()

func shoot():

	if bullet_scene == null:
		return

	can_shoot = false

	var bullet = bullet_scene.instantiate()

	get_tree().current_scene.add_child(bullet)

	bullet.global_position = $ShootPoint.global_position

	await get_tree().create_timer(shoot_delay).timeout

	can_shoot = true

func take_damage():

	if not can_receive_damage:
		return

	can_receive_damage = false

	lives -= 1

	# Avisar al juego que cambió la cantidad de vidas
	get_tree().call_group("game_manager", "update_lives", lives)

	if lives <= 0:
		get_tree().call_group("game_manager", "game_over")
		return

	# Protección temporal
	modulate = Color(1, 0.3, 0.3)

	await get_tree().create_timer(damage_delay).timeout

	if is_inside_tree():
		modulate = Color.WHITE
		can_receive_damage = true
