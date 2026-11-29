extends "res://pixel_art/enemy_visual.gd"

func _process(delta: float) -> void:
	super._process(delta)
	if actor.attacking:
		sprite.flip_h = actor.locked_direction < 0.0
		sprite.position.x = -192.0 if sprite.flip_h else -64.0
