extends Panel

@export var duration: float
@export var max_index: int
@export var dials: PackedStringArray
@export var imgs: PackedStringArray

@onready var bg = $TextureRect
@onready var dial_mng = $Dialogue

var timer: float
var current_index: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	timer = 0.0
	set_scene(current_index)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	timer += delta
	if timer >= duration:
		timer = 0.0
		current_index += 1
		if current_index > max_index:
			end_cinematic()
		else:
			set_scene(current_index)
	pass
	
func set_scene(i: int):
	var tex = load(imgs[i])
	bg.texture = tex
	dial_mng.set_text(dials[i])
	print("SET SCENE NUM: ", i)
	
func end_cinematic():
	# TODO GO TO MENU
	print("END")
	queue_free()
	
func _on_button_pressed() -> void:
	end_cinematic()
	pass # Replace with function body.
