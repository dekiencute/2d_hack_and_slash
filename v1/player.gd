extends "res://actors/player/player.gd"

const PlayerArt := preload("res://v1/art/player_art.gd")
const EXECUTION_TIME := 0.58
const IMPACT_TIME := 0.26
const COUNTER_WINDOW := 0.19
const DIVE_SLASH := preload("res://v1/dive_slash.tres")
const RIPOSTE := preload("res://v1/riposte.tres")

var execution_left := 0.0
var execution_target: Node2D
var counter_left := 0.0
var counter_cooldown := 0.0

func _ready() -> void:
	super._ready()
	add_child(PlayerArt.new())

func _unhandled_input(event: InputEvent) -> void:
	if dead or execution_left > 0.0 or event.is_echo():
		return
	if event.is_action_pressed("execute"):
		if hurt_left <= 0.0:
			get_parent().try_execution()
	elif event.is_action_pressed("counter"):
		if get_parent().best_floor >= 3 and counter_cooldown <= 0.0 and not attacking and hurt_left <= 0.0 and dash_left <= 0.0:
			counter_left = COUNTER_WINDOW
			counter_cooldown = 0.65
	elif event.is_action_pressed("heavy_attack") and Input.is_action_pressed("dive_modifier") and get_parent().best_floor >= 6 and not is_on_floor():
		buffered_action = &"dive"
		buffer_left = INPUT_BUFFER_TIME
	else:
		super._unhandled_input(event)

func _physics_process(delta: float) -> void:
	counter_left = maxf(0.0, counter_left - delta)
	counter_cooldown = maxf(0.0, counter_cooldown - delta)
	if execution_left > 0.0:
		var previous := execution_left
		execution_left = maxf(0.0, execution_left - delta)
		if previous > IMPACT_TIME and execution_left <= IMPACT_TIME and is_instance_valid(execution_target):
			get_parent().execution_impact(execution_target)
		if execution_left <= 0.0:
			execution_target = null
			_return_to_locomotion_state()
		return
	super._physics_process(delta)

func _try_consume_buffer() -> void:
	if buffered_action != &"dive":
		super._try_consume_buffer()
	elif not attacking and not dead and hurt_left <= 0.0:
		buffered_action = &""
		buffer_left = 0.0
		if not is_on_floor():
			air_suspend_left = 0.0
			velocity.y = 740.0
			_start_attack(DIVE_SLASH)

func _position_hitbox(data: AttackData) -> void:
	super._position_hitbox(data)
	if data == DIVE_SLASH:
		hitbox.position.y = 34.0

func on_attack_hit_confirmed(target: Node, data: AttackData, airborne: bool) -> void:
	if data != DIVE_SLASH:
		super.on_attack_hit_confirmed(target, data, airborne)

func _start_dash() -> void:
	counter_left = 0.0
	super._start_dash()

func _start_attack(data: AttackData) -> void:
	counter_left = 0.0
	super._start_attack(data)

func begin_execution(enemy: Node2D) -> void:
	attack_generation += 1
	attacking = false
	hitbox.deactivate()
	buffered_action = &""
	dash_left = 0.0
	counter_left = 0.0
	velocity = Vector2.ZERO
	execution_target = enemy
	execution_left = EXECUTION_TIME
	_face(enemy)

func receive_hit(damage: float, knockback_x: float = 180.0) -> void:
	if execution_left <= 0.0:
		super.receive_hit(damage, knockback_x)

func receive_enemy_strike(enemy: Node2D, damage: float, knockback_x: float) -> void:
	if counter_left > 0.0 and execution_left <= 0.0 and not dead:
		_face(enemy)
		counter_left = 0.0
		animation_state.start(&"Light_02", true)
		enemy.receive_hit(RIPOSTE, facing, self)
		get_parent().counter_impact()
		return
	receive_hit(damage, knockback_x)

func _face(enemy: Node2D) -> void:
	if not is_equal_approx(global_position.x, enemy.global_position.x):
		facing = signf(enemy.global_position.x - global_position.x)
	_update_visual_facing()
