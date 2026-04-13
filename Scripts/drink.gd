extends TextureButton
class_name Drink

@export var hover_scale: float = 1.3

# Données assignées dynamiquement
var data = DrinkData.new("Default Name", "default desc", "res://icon.svg",0,0,0,0,0,0);

var has_been_used: bool = false

var tween: Tween

# Signaux pour communiquer avec le Shop/UI
signal mouse_enter_drink(drink)
signal mouse_exit_drink(drink)
signal drink_used(drink)

func _ready():
	has_been_used = false
	pivot_offset = get_rect().size / 2
	pass
	
func set_data(d: DrinkData):
	data = d
	var tex = load(data.tex_path)
	texture_normal = tex
	
	pass

func _on_mouse_entered():
	if not has_been_used:
		
		#Play the glass sound.
		$HoverSound.play()
		
		if tween:
			tween.kill()
		
		tween = create_tween()
		tween.tween_property(self, "scale", Vector2(hover_scale, hover_scale), 0.15)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_OUT)
		
		emit_signal("mouse_enter_drink", self)

func _on_mouse_exited():
	if not has_been_used:
		if tween:
			tween.kill()
		
		tween = create_tween()
		tween.tween_property(self, "scale", Vector2(1, 1), 0.15)\
			.set_trans(Tween.TRANS_SINE)\
			.set_ease(Tween.EASE_OUT)
		
		emit_signal("mouse_exit_drink", self)

func _on_pressed():
	if has_been_used:
		print("NO! You already used this drink:", data.label)
	else:
		print("You used the drink:", data.label)
		emit_signal("drink_used", self)
		queue_free()
	pass
