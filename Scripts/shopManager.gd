extends Control

class_name ShopManager

@export var start_dialogues: PackedStringArray
@export var cant_exit_dialogues: PackedStringArray

@onready var drink_choice_node = $DrinkChoice
@onready var act_button = $Button
@onready var dialogue_manager = $Dialogue

signal out

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if start_dialogues.size() > 0:
		var index = randi() % start_dialogues.size()
		dialogue_manager.set_text(start_dialogues[index])
	pass # Replace with function body.

func _on_button_pressed() -> void:
	if drink_choice_node.drinked_amount < 1:
		if cant_exit_dialogues.size() > 0:
			var index = randi() % cant_exit_dialogues.size()
			dialogue_manager.set_text(cant_exit_dialogues[index])
	else:
		out.emit()
	pass # Replace with function body.


func _on_debug_pressed() -> void:
	_ready()
	drink_choice_node.init_shop()
	pass # Replace with function body.
