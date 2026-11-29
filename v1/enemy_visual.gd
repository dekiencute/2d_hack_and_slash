extends "res://pixel_art/enemy_visual.gd"

const PoseSheet := preload("res://v1/art/pose_sheet.gd")

var sentinel: Sprite2D
var motion_time := 0.0
var was_dead := false

func _ready() -> void:
	super._ready()
	if actor.role == 0:
		sentinel = PoseSheet.new()
		sentinel.name = "SentinelArt"
		actor.add_child.call_deferred(sentinel)
		sentinel.frame = 15
		sprite.hide()

func _process(delta: float) -> void:
	if sentinel == null:
		super._process(delta)
		if actor.attacking:
			sprite.flip_h = actor.locked_direction < 0.0
			sprite.position.x = -192.0 if sprite.flip_h else -64.0
		return
	if is_instance_valid(actor.target) and not actor.dead and not actor.marked_for_execution:
		sentinel.flip_h = actor.locked_direction < 0.0 if actor.attacking else actor.target.position.x < actor.position.x

	motion_time += delta
	sentinel.position.y = PoseSheet.FEET_OFFSET
	sentinel.modulate = sprite.modulate * sprite.self_modulate
	var pose := 15
	if actor.dead:
		if not was_dead:
			motion_time = 0.0
		pose = 19
		sentinel.position.y += snappedf(20.0 * motion_time / 0.18, 2.0)
		sentinel.modulate.a = clampf(1.0 - motion_time / 0.18, 0.0, 1.0)
	elif actor.rupture_left > 0.0 or actor.marked_for_execution or actor.hitstun_left > 0.0:
		pose = 19
	elif actor.attacking:
		pose = 17 if actor.telegraph_left > 0.0 else 18
	elif absf(actor.velocity.x) > 8.0:
		pose = 16 if int(motion_time * 12.0) % 2 == 0 else 15
		if pose == 16:
			sentinel.position.y -= 2.0
	sentinel.frame = pose
	was_dead = actor.dead
	bar.sync_health(actor.hp, actor.max_hp)
