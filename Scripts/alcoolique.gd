extends "res://Scripts/ennemi.gd"

func _process(delta):
	super._process(delta)
	$polygons/Skeleton2D/AnimationPlayer.play("Walk")
