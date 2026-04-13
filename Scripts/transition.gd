extends Sprite2D

@export var transition_duration: float = 1.5
@export var mid_duration: float = 1.5
@export var transition_sfx: AudioStream

@onready var audio_node = $AudioStreamPlayer2D

var isMakingTransition: bool = false
var isStratingTransition: bool = false
var isMidWaiting: bool = false
var isEndingTransition: bool = false
var timer: float = 0.0

var current_callback: Callable

func _ready() -> void:
	modulate.a = 0.0
	isMakingTransition = false
	timer = 0.0
	audio_node.stream = transition_sfx
	hide()
	
func _process(delta: float) -> void:
	if not isMakingTransition:
		return
	timer += delta
	if isStratingTransition:
		modulate.a = timer / transition_duration
		if timer >= transition_duration:
			timer = 0.0
			audio_node.play()
			current_callback.call()
			isStratingTransition = false
			isMidWaiting = true
	elif isMidWaiting:
		if timer >= mid_duration:
			timer = 0.0
			isMidWaiting = false
			isEndingTransition = true
	elif isEndingTransition:
		modulate.a = 1 - (timer / transition_duration)
		if timer >= transition_duration:
			timer = 0.0
			isEndingTransition = false
			isMakingTransition = false
			hide()
			
func make_transition(callback: Callable):
	if isMakingTransition:
		return
	show()
	timer = 0.0
	current_callback = callback
	isMakingTransition = true
	isStratingTransition = true

func debug_test():
	print("CALLBACK !!")
