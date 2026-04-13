extends Node2D

class_name DrinkChoice

#label: String, _desc: String, _tex_path: String, _max_health:float, _damage:float, _cooldown:float, _regen:float, _alcool:float, _radius:float)

var pool = [
	DrinkData.new("Tu dois être drôle en soirée...", "Toujours utile pour décuver ! (t'en aurais peut être besoin ...)", "res://Assets/drinks/Boisson_eau.png",0,0,1,1,-1,0),
	DrinkData.new("Et un coca, un !", "Coca classique sans whiskey, bien frais chacal, parfait pour se regen !", "res://Assets/drinks/coca.png",0,0,1,0.93,-0.5,0),
	DrinkData.new("Santé !", "Se détendre après le taff, c'est la vie !", "res://Assets/drinks/duff.png",20,0,1,1,1,0),
	DrinkData.new("Alcoolique !", "Poliakov pour finir la journée ? Si tu veux être plus costaud!", "res://Assets/drinks/poliakov.png",0,20,0.93,1,2,0),
	DrinkData.new("Euuuh... T'es sûr que tu veux pas dormir ici ?", "Beaucoup trop alcoolisé, pas du tout efficace, à part pour Trump...", "res://Assets/drinks/desinfectant.png",0,0,1,1,5,0),
	DrinkData.new("Alors, t'en dis quoi ?","Un bon verre de vin ?","res://Assets/drinks/vin.png",0,10,1,0.9,1,1),
	DrinkData.new("Fais gaffe aux mélanges !","Sacré booster celui là !","res://Assets/drinks/redbull.png",-10,0,0.8,1,0,0),
	DrinkData.new("Rafraichissant, hein ?", "Un mojito bien frais ?","res://Assets/drinks/mojito.png",0,0,1,0.8,1,0),
	DrinkData.new("Profite bien !", "Un punch plein de vitamines !","res://Assets/drinks/punch.png",10,10,1,1,1.5,0)
]

var drinked_amount = 0
var current_drinks = []

@export var drink_scene: PackedScene

@onready var spawn_1 = $s_drink_1
@onready var spawn_2 = $s_drink_2
@onready var spawn_3 = $s_drink_3

@onready var dialogue_box = $"../Dialogue"
signal drank(Drink)

func _ready() -> void:
	drinked_amount = 0
	init_shop()
	pass

func init_shop() -> void:
	clear_drinks()
	generate_drinks()
	spawn_drinks()
	pass

func clear_drinks() -> void:
	drinked_amount = 0
	for child in spawn_1.get_children():
		child.queue_free()
	for child in spawn_2.get_children():
		child.queue_free()
	for child in spawn_3.get_children():
		child.queue_free()
	pass

# Called when the node enters the scene tree for the first time.
func generate_drinks() -> void:
	$"../AudioStreamPlayer".play()
	pool.shuffle()
	var i = 0
	while current_drinks.size() < 3:
		i += 1
		current_drinks.push_back(pool[i])
	pass

func spawn_drinks() -> void:
	spawn_drink(spawn_1, current_drinks[0])
	spawn_drink(spawn_2, current_drinks[1])
	spawn_drink(spawn_3, current_drinks[2])
	pass

func spawn_drink(spawn, data):
	var drink_instance: Drink = drink_scene.instantiate()
	drink_instance.set_data(data)
	drink_instance.mouse_enter_drink.connect(hover_drink)
	drink_instance.mouse_exit_drink.connect(unhover_drink)
	drink_instance.drink_used.connect(select_drink)
	spawn.add_child(drink_instance)
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func hover_drink(drink: Drink) -> void:
	dialogue_box.set_text(drink.data.desc)
	pass
	
func unhover_drink(drink: Drink) -> void:
	#dialogue_box.clear_text()
	pass

func select_drink(drink: Drink) -> void:
	drinked_amount += 1
	current_drinks.erase(drink.data)
	if $"../../NiveauTest/Joueur".alcool + drink.data.alcool > 6 :
		dialogue_box.set_text("Je ne peut pas te laisser boire ça dans ton état, va te reposer.")
		return
	dialogue_box.set_text(drink.data.label)
	drank.emit(drink)
	pass
