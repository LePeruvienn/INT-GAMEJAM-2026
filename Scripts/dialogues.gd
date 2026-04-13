extends Control

@onready var node_label: RichTextLabel = $Label

var full_text: String = ""
var visible_characters: int = 0
var typing_speed: float = 0.03
var is_typing: bool = false

func _ready():
	node_label.clear()
	node_label.bbcode_enabled = true  # enable BBCode parsing

func _process(delta: float) -> void:
	if is_typing and visible_characters < full_text.length():
		visible_characters += 1
		_update_label_text()

		if visible_characters >= full_text.length():
			is_typing = false

		await get_tree().create_timer(typing_speed).timeout

func set_text(new_text: String) -> void:
	full_text = new_text
	visible_characters = 0
	is_typing = true
	_update_label_text()  # immediately update
	modulate.a = 1.0

func clear_text() -> void:
	full_text = ""
	node_label.clear()
	visible_characters = 0
	is_typing = false
	modulate.a = 0.0

func _update_label_text() -> void:
	# show first visible_characters normally
	var visible = full_text.substr(0, visible_characters)
	# hide rest by wrapping in transparent color
	var hidden = full_text.substr(visible_characters, full_text.length() - visible_characters)
	node_label.bbcode_text = visible + "[color=transparent]" + hidden + "[/color]"
