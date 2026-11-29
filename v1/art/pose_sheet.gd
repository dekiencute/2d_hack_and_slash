extends Sprite2D

const SHEET := preload("res://v1/art/crimson_obsidian.png")
const COLUMNS := 5
const ROWS := 4
const FEET_OFFSET := -56.0

func _init() -> void:
	texture = SHEET
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hframes = COLUMNS
	vframes = ROWS
	scale = Vector2(2, 2)
	position.y = FEET_OFFSET
