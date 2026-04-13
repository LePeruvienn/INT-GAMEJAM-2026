extends CharacterBody2D

@export var accel = 100
@export var deccel = 0.9

@export var vie: int = 100

var can_attack_range:bool = false
var resting_hand: Vector2

signal died

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$HealthBar.max_value = vie
	$HealthBar.value = vie
	# Stores the resting position of the right hand.
	resting_hand = $polygons/Skeleton2D/Hip/Body/HandRight.position

	
	
	
func _physics_process(delta: float) -> void:
	
	# Move hand back to character with lerp
	$polygons/Skeleton2D/Hip/Body/HandRight.position = $polygons/Skeleton2D/Hip/Body/HandRight.position.lerp(resting_hand, delta * 4)

	
	# Get the player node
	var direction: Vector2
	var tree = get_tree().get_nodes_in_group("joueur")
	if len(tree) == 0:
		direction = Vector2(0, 0)
	else:
		var joueur = get_tree().get_nodes_in_group("joueur")[0]
		direction = Vector2(-global_position + joueur.global_position)
		
		
		
		
	
	# Normalize the input 
	var dir := direction.normalized()
		
	# Update velocity depending on accel and input
	velocity += dir*accel
	
	# Slow down depending on deccell factor
	velocity *= deccel

	move_and_slide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# The ennemy auto-attacks when the player is in range
	# AND has been for a rangetimer amount of time.
	
	
	if len($Attacker.range_ennemies) == 0:
		can_attack_range = false
	
	if ($Attacker.can_attack && len($Attacker.range_ennemies) != 0):
		
		if can_attack_range:
			$Attacker.attack()

			$HitSound.play()
			#modulate = Color(4.503, 4.503, 4.503, 1.0)
			$polygons/Skeleton2D/Hip/Body/HandRight.global_position = $Attacker.get_closest_enemy().position
			
			await get_tree().create_timer(0.1).timeout
			#modulate = Color(1.0, 1.0, 1.0, 1.0)

		elif $RangeTimer.is_stopped():
			$RangeTimer.start()

func hurt(damage: float, player):
	vie -= damage
	$HealthBar.value = vie

	if vie <= 0:
		died.emit()
		queue_free()
		
	# Calculate knockback vector for the enemy.
	var knockback: Vector2 = (global_position - player.global_position).normalized()
	# Apply knockback to the velocity.
	velocity += knockback*2000


func _on_range_timer_timeout() -> void:
	# Called when the player has been in range for long enough.
	can_attack_range = true
