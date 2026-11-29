extends SceneTree

const ARENA := preload("res://v1/descent.tscn")
const LIGHT := preload("res://resources/attacks/light_01.tres")
const LAUNCHER := preload("res://resources/attacks/launcher.tres")
const DIVE_SLASH := preload("res://v1/dive_slash.tres")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
	print("%s: %s" % ["PASS" if condition else "FAIL", message])

func wait_for(seconds: float) -> void:
	await create_timer(seconds, true, false, true).timeout

func tap(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)

func _run() -> void:
	# Run with a disposable APPDATA profile to exercise milestone writes safely.
	if FileAccess.file_exists("user://descent_v1.cfg"):
		push_error("Use a fresh APPDATA directory for descent validation.")
		quit(1)
		return
	change_scene_to_packed(ARENA)
	await scene_changed
	var arena = current_scene
	arena.get_node("CombatFeedback").toggle_mute()
	check(paused and arena.best_floor == 0, "title opens with fresh progression")
	arena.hud.start_requested.emit()
	await wait_for(1.65)
	check(arena.wave == 1 and arena.enemies_root.get_child_count() == 2, "first floor spawns from both sides (floor %d, spawned %d)" % [arena.wave, arena.enemies_root.get_child_count()])
	if arena.enemies_root.get_child_count() != 2:
		quit(1)
		return
	var player = arena.player
	var first = arena.enemies_root.get_child(0)
	var second = arena.enemies_root.get_child(1)
	check(first.position.x < player.position.x and second.position.x > player.position.x, "enemies approach on opposite sides")
	check(arena.request_attack_token(first) and not arena.request_attack_token(second), "floor 1 limits concurrent attackers")
	arena.release_attack_token(first)
	first.position = player.position + Vector2(49, 0)
	second.position = player.position - Vector2(42, 0)
	first.attack_cooldown_left = 2.0
	second.attack_cooldown_left = 2.0
	tap(&"light_attack")
	await wait_for(0.22)
	check(first.hp < first.max_hp, "in-game light input connects through the V0 hitbox")
	first.receive_hit(LIGHT, 1.0, player)
	first.receive_hit(LAUNCHER, 1.0, player)
	check(first.rupture_left > 0.0 and not first.dead, "pressure causes a nonlethal Rupture")
	player.hp = 50.0
	tap(&"execute")
	await process_frame
	check(player.execution_left > 0.0 and first.marked_for_execution, "OT input claims a nearby ruptured enemy")
	second.target = player
	second.locked_direction = 1.0
	second.attack_windup = 0.08
	second._begin_attack()
	player.receive_hit(99.0)
	check(player.hp == 50.0, "OT startup blocks damage")
	await wait_for(0.43)
	check(player.execution_left > 0.0 and player.hp == 64.0 and arena.enemies_alive == 1, "enemy strike is blocked and OT impact heals once")
	player.receive_hit(99.0)
	check(player.hp == 64.0, "OT recovery still blocks damage")
	await wait_for(0.28)
	player.receive_hit(1.0)
	check(player.hp == 63.0, "normal damage resumes after OT")

	tap(&"counter")
	await process_frame
	check(player.counter_left == 0.0, "counter is gated before the milestone")
	var last_floor := 1
	while last_floor <= 6:
		for enemy in arena.enemies_root.get_children():
			if not enemy.dead:
				enemy.finish_execution()
		await wait_for(1.7)
		check(arena.wave == last_floor + 1, "floor %d advances" % last_floor)
		last_floor += 1
		await wait_for(2.4)
		if arena.wave != last_floor:
			quit(1)
			return
	check(arena.best_floor == 6 and arena.wave == 7, "descent continues past the last milestone")
	check(arena.marks.size() > 2, "blood marks survive floor transitions")
	check(arena.request_attack_token(arena.enemies_root.get_child(0)) and arena.request_attack_token(arena.enemies_root.get_child(1)) and arena.request_attack_token(arena.enemies_root.get_child(2)), "deeper floor allows three concurrent threats")

	var counter_target = arena.enemies_root.get_child(0)
	tap(&"counter")
	await process_frame
	var health: float = player.hp
	var enemy_health: float = counter_target.hp
	player.receive_enemy_strike(counter_target, 15.0, 180.0)
	check(player.hp == health and counter_target.hp < enemy_health, "unlocked counter deflects a strike and retaliates")

	player.position.y -= 160.0
	await physics_frame
	await physics_frame
	Input.action_press("dive_modifier")
	tap(&"heavy_attack")
	await wait_for(0.12)
	Input.action_release("dive_modifier")
	check(player.hitbox.attack == DIVE_SLASH and player.velocity.y > 400.0, "unlocked Dive Slash has its own active attack and downward movement")

	player.receive_hit(1000.0)
	check(arena.run_over and arena.hud.menu_kind == "result", "death ends the run")
	arena.restart_run()
	await scene_changed
	arena = current_scene
	check(arena.wave == 0 and arena.best_floor == 6 and arena.player.hp == 100.0, "reload restores milestones and resets run health")
	arena.get_node("CombatFeedback").toggle_mute()
	arena.start_run()
	check(arena.wave == 1, "retry starts at floor 1")
	unload_current_scene()
	await process_frame
	print("RESULT: %d checks, %d failures" % [checks, failures])
	quit(int(failures > 0))
