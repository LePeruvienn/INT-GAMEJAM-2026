extends CanvasLayer

@onready var alcool_progress_bar = $alcool/ProgressBar
@onready var bar_score_label = $Panel/value

@onready var stats_panel = $stats/StatsPanel
@onready var stats_value_max_health = $stats/StatsPanel/PVMax/value
@onready var stats_value_regen = $stats/StatsPanel/Regen/value
@onready var stats_value_damage = $stats/StatsPanel/Degats/value
@onready var stats_value_attack_speed = $stats/StatsPanel/VitesseAttack/value

var current_bar_score = 0
var is_stats_open = true

func _ready() -> void:
	#stats_panel.hide()
	#is_stats_open = false
	pass

func set_alcool(_value) -> void:
	alcool_progress_bar.value = _value
	pass
	
func set_bar_score(_value) -> void:
	bar_score_label.text = _value
	$Panel/value.text = _value
	pass

func update_stats(_player) -> void:
	stats_value_max_health.text = str(_player.max_vie)
	stats_value_regen.text = str(_player.regen_cooldown)
	var attacker=_player.get_node("Attacker")
	stats_value_damage.text =  str(attacker.damage)
	stats_value_attack_speed.text = str(attacker.attack_cooldown)
	set_alcool(_player.alcool*20)
	pass
	
