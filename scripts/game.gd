
extends Node2D

@export var enemy_scene: PackedScene

var current_wave: int = 1
var initial_enemies: int = 10
var current_spawn_amount: int = 20
var game_finished: bool = false

@onready var player = $Player

@onready var spawn_timer = $SpawnTimer
@onready var wave_timer = $WaveTimer
@onready var message_timer = $MessageTimer

@onready var wave_label = $HUD/WaveLabel
@onready var time_label = $HUD/TimeLabel
@onready var lives_label = $HUD/LivesLabel
@onready var enemies_label = $HUD/EnemiesLabel
@onready var message_label = $HUD/MessageLabel

@onready var game_over_panel = $HUD/GameOverPanel

func _ready():

	add_to_group("game_manager")

	# Conectar temporizadores
	spawn_timer.timeout.connect(spawn_enemies)
	wave_timer.timeout.connect(next_wave)
	message_timer.timeout.connect(clear_message)

	# Conectar botones
	$HUD/GameOverPanel/VBoxContainer/RetryButton.pressed.connect(retry_game)
	$HUD/GameOverPanel/VBoxContainer/MenuButton.pressed.connect(return_menu)

	# Configuración inicial
	spawn_enemies()
	spawn_timer.wait_time = 20
	wave_timer.wait_time = 60

	spawn_timer.start()
	wave_timer.start()

	game_over_panel.hide()

	message_label.text = ""

	update_hud()

func _process(delta):

	if game_finished:
		return

	# Mostrar tiempo restante
	time_label.text = "TIEMPO: " + str(ceil(wave_timer.time_left))

	# Mostrar enemigos activos
	enemies_label.text = "ENEMIGOS: " + str(
		get_tree().get_nodes_in_group("enemies").size()
	)

func spawn_enemies():

	if game_finished:
		return

	if enemy_scene == null:
		return

	var screen_width = get_viewport_rect().size.x

	for i in range(current_spawn_amount):

		var enemy = enemy_scene.instantiate()

		add_child(enemy)

		# Posición aleatoria en la parte superior
		enemy.global_position = Vector2(
			randf_range(30, screen_width - 30),
			-40
		)

		# Aumentar velocidad progresivamente
		enemy.speed = randf_range(90.0, 130.0) + (current_wave * 5)

func next_wave():

	if game_finished:
		return

	current_wave += 1

	# Aumentar cantidad de enemigos un 30%
	current_spawn_amount = int(
		ceil(initial_enemies * pow(1.3, current_wave - 1))
	)

	# Mostrar mensaje
	message_label.text = "¡OLEADA SUPERADA!"

	message_timer.start()

	# Reiniciar contador
	wave_timer.start()

	update_hud()

func clear_message():

	message_label.text = ""

func update_lives(lives):

	lives_label.text = "VIDAS: " + str(lives)

func update_hud():

	wave_label.text = "OLEADA: " + str(current_wave)

	time_label.text = "TIEMPO: 60"

	lives_label.text = "VIDAS: " + str(player.lives)

func game_over():

	if game_finished:
		return

	game_finished = true

	spawn_timer.stop()
	wave_timer.stop()
	message_timer.stop()

	player.set_physics_process(false)
	player.set_process(false)

	# Eliminar enemigos que siguen en pantalla
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.queue_free()

	message_label.text = ""

	game_over_panel.show()

	$HUD/GameOverPanel/VBoxContainer/GameOverLabel.text = "GAME OVER"

func retry_game():

	get_tree().change_scene_to_file("res://Scenes/Game.tscn")

func return_menu():

	get_tree().change_scene_to_file("res://Scenes/Menu.tscn")
