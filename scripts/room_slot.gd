class_name RoomSlot
extends Control
## One grid cell of the building. Draws itself as locked / empty / occupied and
## emits `pressed` when tapped. Uses textures from assets/ when present and
## falls back to simple drawn placeholders otherwise.

signal pressed(col: int, floor_num: int)

const SLOT_SIZE := Vector2(98, 70)
const FLOOR_STRIP_HEIGHT: float = 10.0
const PET_SPRITE_SIZE := Vector2(32, 32)
const WALL_COLORS: Array[Color] = [Color("f3d9b1"), Color("f6c9d0"), Color("f7e08a")]

var col: int = 0
var floor_num: int = 1
var _time: float = 0.0


func setup(p_col: int, p_floor: int) -> void:
	col = p_col
	floor_num = p_floor
	custom_minimum_size = SLOT_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_time = float(col + floor_num) * 0.7


func refresh() -> void:
	queue_redraw()


func _process(delta: float) -> void:
	# Only occupied rooms animate (idle pet bob), so only they redraw every frame.
	if GameState.has_room(col, floor_num):
		_time += delta
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit(col, floor_num)
		accept_event()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if floor_num > GameState.floors_unlocked:
		_draw_locked(rect)
	elif GameState.has_room(col, floor_num):
		_draw_room(rect, GameState.get_room(col, floor_num))
	else:
		_draw_empty(rect)


# --- Locked ----------------------------------------------------------------

func _draw_locked(rect: Rect2) -> void:
	var tex: Texture2D = Assets.texture(Assets.ROOM_LOCKED)
	if tex != null:
		draw_texture_rect(tex, rect, false)
		return
	draw_rect(rect, Color(0.12, 0.12, 0.16, 0.85))
	draw_rect(rect.grow(-1.0), Color(1, 1, 1, 0.15), false, 2.0)
	_draw_centered_text("Locked", size.y * 0.5 + 4.0, 12, Color(1, 1, 1, 0.45))


# --- Empty -----------------------------------------------------------------

func _draw_empty(rect: Rect2) -> void:
	var tex: Texture2D = Assets.texture(Assets.ROOM_EMPTY)
	if tex != null:
		draw_texture_rect(tex, rect, false)
	else:
		draw_rect(rect, Color(0.16, 0.19, 0.28, 0.6))
		draw_rect(rect.grow(-1.0), Color(1, 1, 1, 0.45), false, 2.0)
		var c := Vector2(size.x * 0.5, size.y * 0.5 - 8.0)
		draw_line(c + Vector2(-9, 0), c + Vector2(9, 0), Color(1, 1, 1, 0.8), 3.0)
		draw_line(c + Vector2(0, -9), c + Vector2(0, 9), Color(1, 1, 1, 0.8), 3.0)
	_draw_centered_text("$%s" % Util.format_number(GameConfig.ROOM_BUILD_COST), size.y - 10.0, 12, Color(1, 1, 1, 0.9))


# --- Occupied --------------------------------------------------------------

func _draw_room(rect: Rect2, room: Dictionary) -> void:
	var level: int = room["level"]
	var wall_tex: Texture2D = Assets.texture(Assets.room_level_path(level))
	if wall_tex != null:
		draw_texture_rect(wall_tex, rect, false)
	else:
		_draw_room_placeholder(rect, level)

	var pet_type: String = room["pet_type"]
	var variant: int = room["variant"]
	var bob: float = sin(_time * 3.0) * 1.5
	var feet_y: float = size.y - FLOOR_STRIP_HEIGHT + 2.0 + bob
	var pet_x: float = size.x * 0.4

	var pet_tex: Texture2D = Assets.pet_texture(pet_type, variant)
	if pet_tex != null:
		var origin := Vector2(pet_x - PET_SPRITE_SIZE.x * 0.5, feet_y - PET_SPRITE_SIZE.y)
		draw_texture_rect(pet_tex, Rect2(origin, PET_SPRITE_SIZE), false)
	else:
		var colors: Array = GameConfig.PETS[pet_type]["colors"]
		var body: Color = colors[variant]
		_draw_pet_placeholder(Vector2(pet_x, feet_y - PET_SPRITE_SIZE.y * 0.5), pet_type, body)

	_draw_text(Vector2(6, 14), "Lv%d" % level, 11, Color(0.15, 0.1, 0.1))


func _draw_room_placeholder(rect: Rect2, level: int) -> void:
	var wall: Color = WALL_COLORS[level - 1]
	draw_rect(rect, wall)
	# Floor strip
	draw_rect(Rect2(0, size.y - FLOOR_STRIP_HEIGHT, size.x, FLOOR_STRIP_HEIGHT), wall.darkened(0.25))
	# Window
	var win := Rect2(size.x - 36.0, 10.0, 26.0, 24.0)
	draw_rect(win, Color("bfe6ff"))
	draw_rect(win, Color(0.35, 0.25, 0.2), false, 2.0)
	draw_line(win.position + Vector2(win.size.x * 0.5, 0), win.position + Vector2(win.size.x * 0.5, win.size.y), Color(0.35, 0.25, 0.2), 1.5)
	draw_line(win.position + Vector2(0, win.size.y * 0.5), win.position + Vector2(win.size.x, win.size.y * 0.5), Color(0.35, 0.25, 0.2), 1.5)
	# Frame
	draw_rect(rect.grow(-1.0), Color(0.35, 0.25, 0.2), false, 2.0)


func _draw_pet_placeholder(c: Vector2, pet_type: String, body: Color) -> void:
	var dark: Color = body.darkened(0.35)
	var light: Color = body.lightened(0.35)

	# Ears go first so the head overlaps their base.
	match pet_type:
		"cat":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -8), c + Vector2(-5, -19), c + Vector2(-1, -11)]), body)
			draw_colored_polygon(PackedVector2Array([c + Vector2(9, -8), c + Vector2(5, -19), c + Vector2(1, -11)]), body)
		"rabbit":
			draw_rect(Rect2(c + Vector2(-7, -24), Vector2(5, 15)), body)
			draw_rect(Rect2(c + Vector2(2, -24), Vector2(5, 15)), body)
			draw_rect(Rect2(c + Vector2(-6, -21), Vector2(3, 9)), Color("f2a7b5"))
			draw_rect(Rect2(c + Vector2(3, -21), Vector2(3, 9)), Color("f2a7b5"))

	# Body and head
	draw_circle(c + Vector2(0, 6), 10.0, body)
	draw_circle(c + Vector2(0, -5), 8.5, body)

	if pet_type == "dog":
		draw_circle(c + Vector2(-9, -4), 4.0, dark)
		draw_circle(c + Vector2(9, -4), 4.0, dark)
		draw_circle(c + Vector2(0, -2), 3.5, light)
		draw_circle(c + Vector2(0, -3), 1.4, Color.BLACK)

	# Eyes
	draw_circle(c + Vector2(-3.5, -6), 1.2, Color.BLACK)
	draw_circle(c + Vector2(3.5, -6), 1.2, Color.BLACK)


# --- Text helpers ----------------------------------------------------------

func _draw_text(pos: Vector2, text: String, font_size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, color)


func _draw_centered_text(text: String, baseline_y: float, font_size: int, color: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(0, baseline_y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, color)
