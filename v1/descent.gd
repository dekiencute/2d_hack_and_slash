extends "res://pixel_art/arena.gd"

const DESCENT_ENEMY := preload("res://v1/enemy.tscn")
const SAVE_PATH := "user://descent_v1.cfg"
const FLOOR_TINTS := [Color("ffffff"), Color("d9a1ba"), Color("a2b7eb")]
const FLOOR_NAMES := ["HOLLOW", "CINDER", "VEIL"]
const SPAWN_GAP := 0.30
const CLEAR_DELAY := 1.65
const MAX_MARKS := 96

var best_floor := 0
var saved_floor := 0
var pending_enemies := 0
var encounter_left := 0.0
var marks := PackedFloat32Array()
var impact_left := 0.0
var impact_position := Vector2.ZERO
var progress := ConfigFile.new()
var effects: Node2D

func _enter_tree() -> void:
	super._enter_tree()
	_add_key_action("execute", KEY_L)
	_add_key_action("counter", KEY_I)
	_add_key_action("dive_modifier", KEY_S)
	_add_joy_button("execute", JOY_BUTTON_RIGHT_SHOULDER)
	_add_joy_button("counter", JOY_BUTTON_LEFT_SHOULDER)
	_add_joy_axis("dive_modifier", JOY_AXIS_LEFT_Y, 1.0)
	_add_joy_button("dive_modifier", JOY_BUTTON_DPAD_DOWN)
	if progress.load(SAVE_PATH) == OK:
		best_floor = maxi(0, int(progress.get_value("progress", "cleared", 0)))
		saved_floor = best_floor

func _ready() -> void:
	super._ready()
	hud.set_moves(best_floor)
	# World effects stay anchored to the execution point in the fixed arena.
	effects = Node2D.new()
	effects.z_index = 12
	effects.draw.connect(_draw_effects.bind(effects))
	add_child(effects)
	effects.queue_redraw()

func start_run() -> void:
	if started:
		return
	started = true
	hud.hide_menu()
	get_tree().paused = false
	_start_next_wave()

func _process(delta: float) -> void:
	super._process(delta)
	if not started or run_over:
		return
	impact_left = maxf(0.0, impact_left - delta)
	effects.queue_redraw()
	if not spawning_wave and enemies_alive > 0:
		return
	encounter_left -= delta
	if encounter_left > 0.0:
		return
	if spawning_wave:
		_spawn_enemy(pending_enemies - 1)
		pending_enemies -= 1
		spawning_wave = pending_enemies > 0
		encounter_left = SPAWN_GAP
		if not spawning_wave:
			hud.set_message("")
	else:
		_start_next_wave()

func _start_next_wave() -> void:
	wave += 1
	var variant := (wave - 1) % FLOOR_NAMES.size()
	$Forest.modulate = FLOOR_TINTS[variant]
	pending_enemies = mini(7, 2 + (wave - 1) / 2)
	enemies_alive = pending_enemies
	spawning_wave = true
	encounter_left = 0.65
	hud.set_wave(wave, 0)
	hud.set_enemies(enemies_alive)
	hud.set_message("FLOOR %02d  /  %s" % [wave, FLOOR_NAMES[variant]])
	$CombatFeedback.play_sound("wave")

func _spawn_enemy(index: int) -> void:
	var enemy = DESCENT_ENEMY.instantiate()
	var side := -1.0 if (index + wave) % 2 == 0 else 1.0
	var archetype := (index + wave - 1) % 3 if wave >= 3 else (index % 2 if wave == 2 else 0)
	enemy.configure(wave, index, archetype, side)
	enemy.position = Vector2(64.0 + float(index % 3) * 36.0 if side < 0.0 else 1216.0 - float(index % 3) * 36.0, 616.0)
	enemy.died.connect(_on_enemy_died)
	enemies_root.add_child(enemy)

func _on_enemy_died(enemy: Node) -> void:
	release_attack_token(enemy)
	_add_mark(enemy.position.x)
	enemies_alive -= 1
	hud.set_enemies(enemies_alive)
	if enemies_alive > 0 or run_over:
		return

	best_floor = maxi(best_floor, wave)
	if best_floor > saved_floor:
		progress.set_value("progress", "cleared", best_floor)
		if progress.save(SAVE_PATH) == OK:
			saved_floor = best_floor
		else:
			push_warning("Could not save Endless Descent milestone.")
	hud.set_moves(best_floor)
	var unlocked := ""
	match wave:
		3: unlocked = "  ·  RIPOSTE AVAILABLE"
		6: unlocked = "  ·  DIVE SLASH AVAILABLE"
	hud.set_message("FLOOR CLEAR" + unlocked)
	encounter_left = CLEAR_DELAY

func request_attack_token(enemy: Node) -> bool:
	_cleanup_attackers()
	if active_attackers.has(enemy):
		return true
	if active_attackers.size() >= mini(3, 1 + (wave - 1) / 3):
		return false
	active_attackers[enemy] = true
	return true

func try_execution() -> void:
	if not started or run_over or player.execution_left > 0.0:
		return
	var nearest: Node2D
	var distance := 108.0
	for enemy in enemies_root.get_children():
		if enemy.dead or enemy.marked_for_execution or enemy.rupture_left <= 0.0:
			continue
		var delta_pos: Vector2 = enemy.global_position - player.global_position
		var candidate := delta_pos.length()
		if candidate < distance and absf(delta_pos.y) < 72.0:
			distance = candidate
			nearest = enemy
	if nearest:
		nearest.marked_for_execution = true
		nearest.stop_combat()
		nearest._update_label()
		player.begin_execution(nearest)
		hud.set_message("OBLITERATION")

func execution_impact(enemy: Node2D) -> void:
	impact_position = enemy.position + Vector2(0, -38)
	impact_left = 0.21
	player.hp = minf(player.max_hp, player.hp + 14.0)
	player.health_changed.emit(player.hp, player.max_hp)
	$StyleSystem.register_move(&"obliteration", 45.0)
	$HitStop.request(0.065)
	$CombatFeedback.play_sound("hit")
	hud.set_message("")
	enemy.finish_execution()

func counter_impact() -> void:
	$StyleSystem.register_move(&"riposte", 28.0)
	$HitStop.request(0.055)
	$CombatFeedback.play_sound("hit")

func _add_mark(x: float) -> void:
	if marks.size() >= MAX_MARKS:
		marks.remove_at(0)
	marks.append(x)

func _draw_effects(canvas: Node2D) -> void:
	for x in marks:
		canvas.draw_line(Vector2(x - 24.0, 614.0), Vector2(x + 19.0, 614.0), Color("7c293d"), 4.0)
		canvas.draw_line(Vector2(x - 12.0, 612.0), Vector2(x + 23.0, 612.0), Color("a53a48"), 2.0)
	if player.execution_left > 0.10:
		var focus: Vector2 = player.position + Vector2(0, -32)
		canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0.08, 0.015, 0.075, 0.26))
		canvas.draw_arc(focus, 48.0, 0.0, TAU, 32, Color("eabfa1"), 2.0)
	if impact_left > 0.0:
		var alpha := impact_left / 0.21
		canvas.draw_line(impact_position + Vector2(-86, 29), impact_position + Vector2(83, -35), Color(1.0, 0.72, 0.68, alpha), 4.0)

func _finish_run(won: bool) -> void:
	super._finish_run(won)
	hud.menu_body.text = "Floor reached    %02d\nBest floor cleared    %02d\nPeak Style score    %04d\n\nMilestone moves carry into the next descent." % [wave, best_floor, int($StyleSystem.peak_score)]
