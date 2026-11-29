extends "res://actors/enemies/dummy_enemy.gd"

const RUPTURE_TIME := 3.2
const RUPTURE_THRESHOLD := 3.0

var rupture_left := 0.0
var posture := 0.0
var marked_for_execution := false
var locked_direction := 0.0
var slot := 0
var role := 0
var approach_side := 1.0

func configure(depth: int, index: int, archetype: int, side: float) -> void:
	slot = index
	role = archetype
	approach_side = side
	match role:
		0:
			max_hp = 62.0
			move_speed = 165.0
			attack_range = 54.0
			attack_windup = 0.32
			base_color = Color("ff827d")
		1:
			max_hp = 86.0
			move_speed = 105.0
			attack_range = 74.0
			attack_windup = 0.55
			attack_damage = 15.0
			base_color = Color("edb373")
		2:
			max_hp = 72.0
			move_speed = 130.0
			attack_range = 108.0
			attack_windup = 0.43
			base_color = Color("ad9ff5")
	attack_cooldown = maxf(0.55, 1.25 - float(depth - 1) * 0.055)
	hp = max_hp

func _ready() -> void:
	super._ready()
	body_visual.self_modulate = base_color

func _physics_process(delta: float) -> void:
	if dead or marked_for_execution:
		return
	if rupture_left > 0.0:
		rupture_left = maxf(0.0, rupture_left - delta)
		if rupture_left <= 0.0:
			body_visual.self_modulate = base_color
		_update_label()
	posture = maxf(0.0, posture - delta * 0.25)
	super._physics_process(delta)

func _update_ai(delta: float) -> void:
	if attacking or not is_instance_valid(target):
		super._update_ai(delta)
		return
	if rupture_left > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 1000.0 * delta)
		return
	var offset := target.global_position - global_position
	if absf(offset.x) > 100.0:
		approach_side = -signf(offset.x)
	if is_on_floor() and absf(offset.x) <= attack_range and absf(offset.y) <= 68.0:
		if attack_cooldown_left <= 0.0 and _request_attack_token():
			locked_direction = -approach_side if is_zero_approx(offset.x) else signf(offset.x)
			_begin_attack()
			return

	var spacing := attack_range * 0.65
	if attack_cooldown_left > 0.0 or absf(offset.y) > 68.0:
		spacing += 50.0 + float(slot % 3) * 22.0
	var desired_x := clampf(target.global_position.x + approach_side * spacing, -43.0, 1323.0)
	var movement := (desired_x - global_position.x) * 4.0
	for ally in get_parent().get_children():
		if ally == self or ally.dead:
			continue
		var gap: float = global_position.x - ally.global_position.x
		if absf(gap) < 48.0 and absf(global_position.y - ally.global_position.y) < 56.0:
			var separation := signf(gap) if not is_zero_approx(gap) else (1.0 if slot > ally.slot else -1.0)
			movement += separation * (48.0 - absf(gap)) * 5.0
	velocity.x = move_toward(velocity.x, clampf(movement, -move_speed, move_speed), 850.0 * delta)

func _begin_attack() -> void:
	attacking = true
	action_generation += 1
	var generation := action_generation
	velocity.x = 0.0
	body_visual.self_modulate = Color("ffdb60")
	telegraph_left = attack_windup
	hp_label.text = "< STRIKE" if locked_direction < 0.0 else "STRIKE >"

	await get_tree().create_timer(attack_windup, false).timeout
	if generation != action_generation or dead:
		return
	if is_instance_valid(target):
		var offset := target.global_position - global_position
		var forward := offset.x * locked_direction
		if forward >= -10.0 and forward <= attack_range + 14.0 and absf(offset.y) <= 68.0:
			target.receive_enemy_strike(self, attack_damage, locked_direction * attack_knockback)
	if generation != action_generation:
		return
	body_visual.self_modulate = Color("ff7048")
	await get_tree().create_timer(attack_recovery, false).timeout
	if generation == action_generation:
		_finish_attack(true)

func receive_hit(attack: AttackData, facing: float, attacker: Node) -> void:
	if dead or marked_for_execution:
		return
	super.receive_hit(attack, facing, attacker)
	if dead or rupture_left > 0.0:
		return
	posture += 2.0 if attack.move_id in [&"launcher", &"riposte"] else 1.2
	if posture >= RUPTURE_THRESHOLD:
		posture = 0.0
		rupture_left = RUPTURE_TIME
		body_visual.self_modulate = Color("6fffe1")
		_update_label()

func _update_label() -> void:
	super._update_label()
	if marked_for_execution or rupture_left > 0.0:
		hp_label.text = "RUPTURE  [L/RB]" if not marked_for_execution else "EXECUTION"
	elif posture > 0.0 and not attacking:
		hp_label.text = "%d / 3" % mini(2, int(ceil(posture)))

func finish_execution() -> void:
	hp = 0.0
	_update_label()
	_die()
