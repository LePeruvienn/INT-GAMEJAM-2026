extends Area2D
class_name Attacker

@export var radius: int
@export var max_stacked_attack_amount: int = 3
@export var attack_cooldown: float
@export var ennemy_group: String
@export var damage: float

var stacked_attack_amount: int
var range_ennemies = [] # Stores ennemies that are in radius.
var can_attack: bool = true

signal attack_gained # Signal is emmited when the attacker gain an attack
signal attack_losed # Signal send when attacker losed an attack

func get_closest_enemy() -> CharacterBody2D:
	if len(range_ennemies) == 0:
		return null
	var min = 9999999
	var min_enemy = range_ennemies[0]
	for enemy in range_ennemies:
		var dist = global_position.distance_to(enemy.global_position)
		if dist < min:
			min = dist
			min_enemy = enemy
	return min_enemy
			


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Change the radius of the function and update the attack cooldown.
	# Duplicate the collision shape to allow for instance independent changes
	$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	$CollisionShape2D.shape.radius = 100
	$AttackCooldown.wait_time = attack_cooldown
	
	stacked_attack_amount = max_stacked_attack_amount
	

	
# Attempts to attack the nearest ennemy.
func attack() -> void:
	var target = get_closest_enemy() # Gets the closest enemy
	if target != null && can_attack: # Checks if the attack cooldown is out...
		target.hurt(damage, get_parent()) # ...if yes, hurt target
		stacked_attack_amount -= 1
	elif can_attack:
		stacked_attack_amount -= 1
	if stacked_attack_amount == 0:
		can_attack = false
	# In all cases, reset the attack cooldown:
	attack_losed.emit()
	$AttackCooldown.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Make sure the wait time of the timer is up to date (when cooldown is updated).
	$AttackCooldown.wait_time = attack_cooldown

	
	# Update collision radius with the actual radius.
	$CollisionShape2D.shape.radius = radius
	
func _on_attack_cooldown_timeout() -> void:
	# Reenables the attacker to attack once the cooldown is timed out.
	if not can_attack:
		can_attack = true
	if stacked_attack_amount < max_stacked_attack_amount:
		stacked_attack_amount += 1
		$AttackCooldown.start()
		attack_gained.emit() # According to spec, this is emmited for use in Player


func _on_body_shape_entered(body_rid: RID, ennemy: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	# Ran when an ennemy enters the Attacker's range.
	if ennemy.is_in_group(ennemy_group):
		range_ennemies.append(ennemy)

func _on_body_shape_exited(body_rid: RID, ennemy: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	# Deletes ennemies from the array when they exit the Range.
	# A null check is required in case the enemy dissapears because of death.
	if ennemy == null:
		pass
	elif ennemy.is_in_group(ennemy_group):
		range_ennemies.erase(ennemy)
