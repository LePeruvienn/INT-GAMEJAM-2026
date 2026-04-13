extends Node


var nb_ennemis = 0;
var level_end = false
var button
var pos_ini
@onready var joueur = $NiveauTest/Joueur
@onready var transition_manager = $Ui/TransitionBackground
var nouveau_combat

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	nouveau_combat = preload("res://Scenes/NiveauTest.tscn")
	# Hide Statistics during the fighting phase.
	$Ui/stats.hide()
	
	#Connexion des signaux
	init_sgnaux_testniveau()
	$Shop.out.connect(_on_button_pressed)
	$Shop/DrinkChoice.drank.connect(_on_drank)
	$Ui/PauseButton.pressed.connect(_on_pause_pressed)
	$Ui/Pause/Button.pressed.connect(_on_continue_pressed)
	$Ui/DeathScreen/Button.pressed.connect(_on_recommencer)
	$Ui/Pause/Menu.pressed.connect(_on_menu_pressed)
	$Ui/DeathScreen/Menu.pressed.connect(_on_menu_pressed)
	$MainMenu/Jouer.pressed.connect(_on_jouer)
	
	
	
	$Shop.visible = false
	$Shop.set_process_mode(PROCESS_MODE_DISABLED)
	pos_ini = joueur.global_position
	$Ui.update_stats(joueur)
	$Ui/Pause.hide()
	$Ui/DeathScreen.hide()
	
	_on_menu_pressed()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if nb_ennemis == 0 and level_end:
		
		# Play the drank sound.
		$DrinkSound.play()
		# Show Statistics during the shop phase.s
		level_end=false
		transition_manager.make_transition(go_shopping)

func go_shopping():
	# Show Statistics during the shop phase.
	$Ui/stats.show()
	$NiveauTest.visible = false
	$NiveauTest.set_process_mode(PROCESS_MODE_DISABLED)
	$Shop.set_process_mode(PROCESS_MODE_ALWAYS)
	$Shop.visible = true
	$Camera2D.make_current()
	$Shop._on_debug_pressed()
	$NiveauTest/Joueur/EnemySpawner.start_new_wave()
		
func _on_ennemy_spawner_nouvel_ennemi():
	nb_ennemis += 1
	print("+1")
	
func _on_spawner_end():
	level_end = true
	print("changes")
	
func _on_ennemi_died():
	nb_ennemis -=1
	
func _on_button_pressed():
	print("suivant")
	transition_manager.make_transition(init_fight)
	$NiveauTest/Tuto.hide()
	
func _on_drank(drink:Drink):
	
	
	# Play the drank sound.
	$DrinkSound.play()
	
	# Apply all changes to player data.
	# Check if alcohol would become negative or over a max value:
	if joueur.alcool + drink.data.alcool < 0:
		joueur.alcool = 0
	elif joueur.alcool + drink.data.alcool > 6:
		joueur.alcool = 6
	else:	
		joueur.alcool += drink.data.alcool
	joueur.max_vie += drink.data.max_health
	joueur.regen_cooldown *= drink.data.regen
	var attacker: Attacker = joueur.get_node("Attacker") 
	attacker.damage += drink.data.damage
	attacker.attack_cooldown *= drink.data.cooldown
	attacker.radius += drink.data.radius
	$Ui.update_stats(joueur)
	pass
	
func _on_pause_pressed():
	$Ui/Pause.show()
	if $Shop.visible:
		$Shop.set_process_mode(PROCESS_MODE_DISABLED)
	else :
		$NiveauTest.set_process_mode(PROCESS_MODE_DISABLED)
		
func _on_continue_pressed():
	$Ui/Pause.hide()
	if $Shop.visible:
		$Shop.set_process_mode(PROCESS_MODE_ALWAYS)
	else :
		$NiveauTest.set_process_mode(PROCESS_MODE_ALWAYS)
	
func init_fight():
	# Dirty update to the score counter.
	$Ui.set_bar_score(str(  int($Ui.bar_score_label.text) + 1))
	# Hide Statistics during the fighting phase.
	$Ui/stats.hide()
	# Show the fighting scene instead of the shop.
	$Shop.visible = false
	$NiveauTest.set_process_mode(PROCESS_MODE_ALWAYS)
	joueur.global_position = pos_ini
	joueur.velocity = Vector2.ZERO
	nb_ennemis = 0
	level_end = false
	$NiveauTest.visible = true
	$Shop.set_process_mode(PROCESS_MODE_DISABLED)
	$NiveauTest/Joueur/Camera2D.make_current()
	$NiveauTest/Joueur/EnemySpawner.spawning = true
	
	
func init_sgnaux_testniveau():
	#Connexion des signaux
	var spawner = $NiveauTest/Joueur/EnemySpawner
	spawner.nouvel_ennemi.connect(_on_ennemy_spawner_nouvel_ennemi)
	spawner.end.connect(_on_spawner_end)
	spawner.died.connect(_on_ennemi_died)
	joueur.death.connect(_on_player_death)

func _on_player_death():
	death.call_deferred()

func _on_recommencer():
	$Ui/DeathScreen.hide()
	$NiveauTest.set_process_mode(PROCESS_MODE_ALWAYS)
	$NiveauTest.name="OldLevel"
	$OldLevel.queue_free()
	var combat = nouveau_combat.instantiate()
	add_child(combat)
	combat.name = "NiveauTest"
	joueur = $NiveauTest/Joueur
	print(joueur)
	$Ui.bar_score_label.text ="0"
	$Ui.set_alcool(20)
	init_fight()
	init_sgnaux_testniveau()
	$NiveauTest/Joueur/EnemySpawner.reset_spawner()
	
func death():
	$Ui/DeathScreen.show()
	$NiveauTest.set_process_mode(PROCESS_MODE_DISABLED)
	
func _on_menu_pressed():
	$Camera2D.make_current()
	$Ui/Pause.hide()
	$Ui/DeathScreen.hide()
	$Ui.hide()
	$MainMenu.show()
	_on_player_death()
	$NiveauTest.hide()
	
func _on_jouer():
	$MainMenu.hide()
	$Ui.show()
	_on_recommencer()
