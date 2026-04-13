extends Node2D

@onready var policier = preload("res://Scenes/Policier.tscn")
@onready var alcoolique = preload("res://Scenes/Alcoolique.tscn")

@export var start_spawn_delay: float
@export var start_max_enemy_amount: int

@export var spawn_delay_mult: float = 0.8
@export var max_enemy_amount_mult: float = 1.5
@export var max_enemy_amount_add: int = 5


@export var taux_alcoolique: float = 0.5

var spawn_delay: float
var max_enemy_amount: int
var enemy_amount: int = 0

var spawning: bool = true

signal end
signal nouvel_ennemi
signal died

var luck: float;

func _ready():
	reset_spawner()
	
func _process(delta: float):
	# Check if the spawner is in the bar. If yes, then stop spawning.
	if global_position.x > 7300:
		spawning = false
		end.emit()
		

func _on_timer_timeout() -> void:
	luck = randf() # Draw a number between 0 and 1
	var instance;
	print(enemy_amount, "<", max_enemy_amount, " : ", $Timer.wait_time)
	if spawning && enemy_amount <  max_enemy_amount:
		if (luck < taux_alcoolique):
			instance = alcoolique.instantiate()
		else:
			instance = policier.instantiate()
		get_parent().get_parent().add_child(instance)
		instance.global_position = global_position
		$Timer.start()
		instance.died.connect(_on_ennemi_died)
		nouvel_ennemi.emit()
		enemy_amount += 1
		print("Enemy amount: ", enemy_amount)

func _on_ennemi_died():
	died.emit()
	
func reset_spawner():
	spawn_delay = start_spawn_delay
	$Timer.wait_time = spawn_delay
	max_enemy_amount = start_max_enemy_amount
	enemy_amount = 0

func start_new_wave():
	spawn_delay *= spawn_delay_mult
	max_enemy_amount = floor(max_enemy_amount * max_enemy_amount_mult) + max_enemy_amount_add
	enemy_amount = 0
	$Timer.wait_time = spawn_delay
	print("NEW WAVE: ", spawn_delay, " : ", max_enemy_amount)
