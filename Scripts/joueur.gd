extends CharacterBody2D


@export var accel = 100
@export var deccel = 0.9
@export var alcool = 0
@export var regen_cooldown = 0.5
@export var regen_value = 1
@export var vie: float = 100
@export var max_vie: float = 200
@export var alcool_deccel = 20.

@onready var label_stacked_attack = $AttackBar/StackAmount
@onready var attacker_scene = $Attacker

signal death

var regen_time: float = 0
var resting_hand: Vector2

func update_reach_circle():
	var ratio = 0.004
	$ReachCircle.transform = Transform2D(0., Vector2(ratio*$Attacker.radius, ratio*$Attacker.radius), 0., Vector2(0, -1))


func _ready():
	# Adds self to player group if not done already.
	add_to_group("joueur")
	# Sets the health bar to the appropriate values.
	update_vie_max()
	$HealthBar.value = vie
	label_stacked_attack.text = str(attacker_scene.stacked_attack_amount)
	
	# Stores the resting position of the right hand.
	resting_hand = $polygons/Skeleton2D/Hip/Body/HandRight.position

func _physics_process(delta: float) -> void:

	update_reach_circle()

	# Get the input directions
	var direction_x := Input.get_axis("left", "right")
	var direction_y := Input.get_axis("up", "down")
	
	# Normalize the input 
	var dir := Vector2(direction_x, direction_y)
	if dir != Vector2.ZERO:
		
			$polygons/Skeleton2D/AnimationPlayer.play("Walk")
		
			dir += alcool_effect()
			dir.normalized()
			# Update velocity depending on accel and input
			velocity += dir*(max(accel-alcool*alcool_deccel,0))
	
			# Slow down depending on deccell factor
			velocity *= deccel
	
	if dir==Vector2.ZERO:
		velocity *= lerp(0.9,1.,1.-1./(alcool+1.))
		$polygons/Skeleton2D/AnimationPlayer.animation_set_next("Walk", "reset3")

	move_and_slide()
	
	# Move hand back to character with lerp
	$polygons/Skeleton2D/Hip/Body/HandRight.position = $polygons/Skeleton2D/Hip/Body/HandRight.position.lerp(resting_hand, delta * 4)

	
func _process(delta: float) -> void:
	# Handling regen
	handle_regen(delta)
	# Handle the bar not updating its max value
	$HealthBar.max_value = max_vie
	# Handling attacks here:
	if Input.is_action_just_pressed("attack"):
		if len($Attacker.range_ennemies) != 0 && $Attacker.can_attack:
			$HitSound.play()
			$polygons/Skeleton2D/Hip/Body/HandRight.global_position = $Attacker.get_closest_enemy().position
		else:
			$MissSound.play()
			$polygons/Skeleton2D/PoingPlayer.play("Miss")
		$Attacker.attack()
		
		
	# Set attack bar max value.
	$AttackBar.max_value = $Attacker.attack_cooldown
	# Update the attack bar according to timer progress.
	$AttackBar.value =  $Attacker.attack_cooldown - $Attacker/AttackCooldown.time_left
		
# Function that lowers Vie when receiving damage.
func hurt(damage: float, enemy) -> void:
	print("j'ai bobo: ", damage)
	vie -= damage # Enlever les dégâts de l'attaque à la vie du joueur
	$HealthBar.value = vie
	
	#$polygons.modulate = Color(0.902, 0.0, 0.0, 1.0)
	
	# Calculate knockback vector for the enemy.
	var knockback: Vector2 = (global_position - enemy.global_position).normalized()
	# Apply knockback to the velocity.
	velocity += knockback*600
	
	if vie <= 0: # Si le joueur n'a plus de vie...
		death.emit() # dire qu'il est mort

func heal(value: float):
	vie += value # Enlever les dégâts de l'attaque à la vie du joueur
	if vie > max_vie:
		vie = max_vie
	$HealthBar.value = vie
	#$polygons.modulate = Color(0.902, 0.0, 0.0, 1.0)

func update_vie_max():
	$HealthBar.max_value = max_vie

func _on_attacker_attack_gained() -> void:
	label_stacked_attack.text = str(attacker_scene.stacked_attack_amount)
	$ChargeSound.pitch_scale = 0.7 + attacker_scene.stacked_attack_amount * 0.05
	$ChargeSound.play()

func _on_attacker_attack_losed() -> void:
	label_stacked_attack.text = str(attacker_scene.stacked_attack_amount)
	pass # Replace with function body.
	
func alcool_effect():
	var perturb := Vector2(randfn(0,alcool),randfn(0,alcool))
	return perturb
	
func handle_regen(delta: float):
	regen_time += delta
	if regen_time >= regen_cooldown:
		heal(regen_value)
		regen_time = 0.0
