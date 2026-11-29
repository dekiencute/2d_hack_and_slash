extends Node2D

const PoseSheet := preload("res://v1/art/pose_sheet.gd")

const IDLE := [0, 0, 1, 1]
const RUN := [2, 3, 2, 3]
const OT_FOLLOW_THROUGH := 0.41
const OT_SETTLE := 0.50

var actor
var puppet: Sprite2D
var locomotion_time := 0.0
var previous_state: StringName
var attack: AttackData
var attack_started_at := 0
var execution_stride := 0.0

func _ready() -> void:
	actor = get_parent()
	actor.sprite.hide()
	puppet = PoseSheet.new()
	name = "CrimsonObsidian"
	add_child(puppet)
	actor.attack_started.connect(_on_attack)
	_process(0.0)

func _on_attack(data: AttackData) -> void:
	attack = data
	attack_started_at = actor.attack_generation

func _process(delta: float) -> void:
	var state: StringName = actor.animation_state.get_current_node()
	if state != previous_state:
		locomotion_time = 0.0
		previous_state = state
	locomotion_time += delta
	puppet.flip_h = actor.facing < 0.0
	puppet.modulate = actor.sprite.modulate
	puppet.position = Vector2(0.0, PoseSheet.FEET_OFFSET)
	puppet.rotation = 0.0
	var pose := 0

	if actor.dead:
		pose = 13
		puppet.position.y += 14.0
	elif actor.execution_left > 0.0:
		var elapsed: float = actor.EXECUTION_TIME - actor.execution_left
		if actor.execution_left > actor.IMPACT_TIME:
			pose = 11 if elapsed >= 0.105 else 10
		elif elapsed < OT_FOLLOW_THROUGH:
			pose = 12
		else:
			pose = 13 if elapsed < OT_SETTLE else 14
		if is_instance_valid(actor.execution_target):
			var delta_x: float = actor.execution_target.position.x - actor.position.x
			execution_stride = clampf(delta_x - actor.facing * 45.0, -40.0, 40.0)
		var amount := clampf((elapsed - 0.22) / 0.10, 0.0, 1.0) * clampf(actor.execution_left / 0.15, 0.0, 1.0)
		puppet.position.x = snappedf(execution_stride * amount, 2.0)
	elif actor.dash_left > 0.0:
		pose = 4
	elif actor.hurt_left > 0.0:
		pose = 7
	elif actor.attacking and attack != null and attack_started_at == actor.attack_generation:
		pose = _attack_pose(state)
	elif not actor.is_on_floor() and actor.velocity.y < -45.0:
		pose = 2
	elif not actor.is_on_floor():
		pose = 3
	elif absf(actor.velocity.x) > 28.0:
		var phase := int(locomotion_time * 12.0) % RUN.size()
		pose = RUN[phase]
		if phase >= 2:
			puppet.position.y -= 2.0
	else:
		pose = IDLE[int(locomotion_time * 4.0) % IDLE.size()]
	puppet.frame = pose
	queue_redraw()

func _attack_pose(state: StringName) -> int:
	var active: bool = actor.hitbox.attack == attack
	if attack.move_id in [&"air_heavy", &"dive_slash"]:
		return 9 if active else 11
	if attack.move_id == &"launcher":
		return 8 if active else 5
	if active:
		return 6
	var elapsed: float = actor.animation_state.get_current_play_position()
	if state == attack.animation_state and elapsed < attack.startup + 1.0 / Engine.physics_ticks_per_second:
		return 5
	return 7

func _draw() -> void:
	if not is_instance_valid(actor) or actor.dead:
		return
	var direction: float = actor.facing
	if actor.dash_left > 0.0:
		for i in range(3):
			var offset := float(i) * 14.0
			draw_line(Vector2((-28.0 - offset) * direction, -28.0 - float(i) * 8.0),
				Vector2((-80.0 - offset) * direction, -28.0 - float(i) * 8.0),
				Color(0.92, 0.22, 0.39, 0.42 - float(i) * 0.10), 2.0)
	elif actor.hitbox.attack != null:
		var center := Vector2(28.0 * direction, -39.0)
		var angle := -0.7 if direction > 0.0 else PI - 0.65
		draw_arc(center, 49.0, angle, angle + 1.32, 10, Color("f14f73"), 3.0)
		draw_arc(center, 53.0, angle + 0.22, angle + 1.0, 8, Color("ffbd9e"), 2.0)
