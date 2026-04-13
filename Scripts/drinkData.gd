extends Resource

class_name DrinkData

var label: String
var desc: String
var tex_path: String

var max_health: float
var damage: float
var cooldown : float
var regen :float
var alcool : float
var radius : float

func _init(_label: String, _desc: String, _tex_path: String, _max_health:float, _damage:float, _cooldown:float, _regen:float, _alcool:float, _radius:float):
	label = _label
	desc = _desc
	tex_path = _tex_path
	max_health=_max_health
	damage=_damage
	cooldown=_cooldown
	regen=_regen
	alcool = _alcool
	radius = _radius
	
