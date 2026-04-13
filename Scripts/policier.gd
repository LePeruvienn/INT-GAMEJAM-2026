extends "res://Scripts/ennemi.gd"

var can_attack_timer = false

func _physics_process(delta: float) -> void:
	# Move hand back with LERP
	$polygons/Skeleton2D/Hip/Body/HandRight.position = $polygons/Skeleton2D/Hip/Body/HandRight.position.lerp(resting_hand, delta * 4)

	
	# Get the player node
	var direction: Vector2 # Base direction
	var dir: Vector2 # Normalized direction
	var tree = get_tree().get_nodes_in_group("joueur")
	if len(tree) == 0:
		direction = Vector2(0, 0)
	else:
		# We are going to change this so that the policier stops when enemy is in range
		var joueur = get_tree().get_nodes_in_group("joueur")[0]
		var distance = joueur.global_position.distance_to(global_position)
		
		if distance > $Attacker.radius - 3: # If enemy is not at least in Range - 20px...
			direction = Vector2(-global_position + joueur.global_position)
			dir = direction.normalized()
			$polygons/Skeleton2D/AnimationPlayer.play("Walk")

		else: # Otherwise, don't move
			dir = Vector2(0, 0)
			$polygons/Skeleton2D/AnimationPlayer.animation_set_next("Walk", "reset3")

		
	# Update velocity depending on accel and input
	velocity += dir*accel
	
	# Slow down depending on deccell factor
	velocity *= deccel

	move_and_slide()
