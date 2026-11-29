extends "res://ui/hud.gd"

var moves_label: Label

func _ready() -> void:
	super._ready()
	_label("A/D Move · Space Jump · Shift Dash · J Light · K Heavy · L OT · R Retry · Esc Pause", Rect2(40, 657, 1020, 26), 15)
	for child in root.get_children():
		if child is Label and child.text.begins_with("A / D  Move"):
			child.hide()
	for child in overlay.get_children():
		if child is Label and child.text.begins_with("COMBAT LAB"):
			child.text = "ENDLESS DESCENT   /   V1 PROTOTYPE"
	moves_label = _label("", Rect2(40, 155, 420, 27), 14, GOLD)

func set_wave(current: int, _total: int) -> void:
	wave_label.text = "FLOOR  %02d" % current

func set_moves(best: int) -> void:
	if best < 3:
		moves_label.text = "CLEAR 03  ·  RIPOSTE"
	elif best < 6:
		moves_label.text = "I / LB  RIPOSTE   ·   CLEAR 06  ·  DIVE SLASH"
	else:
		moves_label.text = "I / LB  RIPOSTE   ·   S + K / DOWN + Y  DIVE SLASH"

func show_title() -> void:
	super.show_title()
	menu_body.text = "Clear each floor to descend. Health carries between floors.\n\nA / D Move · Space Double jump · Shift Dash\nJ Ground / air combo · K Launcher / air heavy · L Execute\nPad: Left stick · A Jump · B Dash · X Light · Y Heavy · RB Execute\n\nMix attacks to Rupture enemies. Execute nearby teal enemies to recover health.\nClear floors 3 and 6 to permanently unlock Riposte and Dive Slash."
	menu_button.text = "START DESCENT   [ENTER / A]"

func show_pause() -> void:
	super.show_pause()
	menu_body.text = "L / RB    Execute a nearby ruptured enemy\nI / LB    Riposte just before a strike (clear floor 3)\nS + K / Down + Y    Dive Slash while airborne (clear floor 6)\n\nR / Back    Retry from floor 1\nEsc / Start    Resume"
