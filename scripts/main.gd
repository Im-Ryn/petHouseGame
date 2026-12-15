extends Control
## Main screen: HUD on top, the apartment building in the middle, hint bar below.
## The whole UI is built in code, so there is nothing to wire up in the editor.

const FLOOR_LABEL_WIDTH: float = 22.0
const ROW_SEPARATION: int = 4

var _money_label: Label
var _income_label: Label
var _rooms_label: Label
var _slots: Array[RoomSlot] = []
var _popup: RoomPopup
var _toast: Label
var _toast_tween: Tween


func _ready() -> void:
	_build_ui()
	GameState.state_changed.connect(_refresh)
	GameState.message.connect(_show_toast)
	_refresh()


# --- Layout ----------------------------------------------------------------

func _build_ui() -> void:
	_add_background()

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)
	Util.fill(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)

	column.add_child(_build_hud())

	var building_holder := CenterContainer.new()
	building_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(building_holder)
	building_holder.add_child(_build_building())

	column.add_child(_build_bottom_bar())

	# Overlays are added last so they draw on top.
	_popup = RoomPopup.new()
	add_child(_popup)

	_toast = Label.new()
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_font_size_override("font_size", 13)
	var toast_style := StyleBoxFlat.new()
	toast_style.bg_color = Color(0.1, 0.12, 0.2, 0.92)
	toast_style.set_corner_radius_all(8)
	toast_style.set_content_margin_all(8)
	_toast.add_theme_stylebox_override("normal", toast_style)
	_toast.modulate.a = 0.0
	add_child(_toast)
	_toast.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_toast.offset_left = 24
	_toast.offset_right = -24
	_toast.offset_top = -96
	_toast.offset_bottom = -58


func _add_background() -> void:
	var bg := TextureRect.new()
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var sky: Texture2D = Assets.texture(Assets.SKY)
	if sky != null:
		bg.texture = sky
	else:
		var gradient := Gradient.new()
		gradient.colors = PackedColorArray([Color("7ec8f0"), Color("e3f5ff")])
		gradient.offsets = PackedFloat32Array([0.0, 1.0])
		var gradient_tex := GradientTexture2D.new()
		gradient_tex.gradient = gradient
		gradient_tex.fill_from = Vector2(0.5, 0.0)
		gradient_tex.fill_to = Vector2(0.5, 1.0)
		gradient_tex.width = 4
		gradient_tex.height = 256
		bg.texture = gradient_tex

	add_child(bg)
	Util.fill(bg)


func _build_hud() -> Control:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.12, 0.2, 0.88)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)

	_money_label = _make_label(22, Color("ffd54a"))
	_income_label = _make_label(12, Color("b8f2c0"))
	_rooms_label = _make_label(12, Color(1, 1, 1, 0.8))
	box.add_child(_money_label)
	box.add_child(_income_label)
	box.add_child(_rooms_label)
	return panel


func _building_width() -> float:
	var slots_width: float = (RoomSlot.SLOT_SIZE.x + ROW_SEPARATION) * GameConfig.COLUMNS - ROW_SEPARATION
	return FLOOR_LABEL_WIDTH + ROW_SEPARATION + slots_width


func _build_building() -> Control:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", ROW_SEPARATION)
	column.add_child(_make_decor(Assets.ROOF, Vector2(_building_width(), 26), _draw_roof))
	for floor_num in range(GameConfig.MAX_FLOORS, 0, -1):
		column.add_child(_build_floor_row(floor_num))
	column.add_child(_make_decor(Assets.GROUND, Vector2(_building_width(), 16), _draw_ground))
	return column


func _build_floor_row(floor_num: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", ROW_SEPARATION)

	var number := Label.new()
	number.text = str(floor_num)
	number.custom_minimum_size = Vector2(FLOOR_LABEL_WIDTH, 0)
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	number.add_theme_color_override("font_color", Color.WHITE)
	number.add_theme_color_override("font_outline_color", Color(0.1, 0.12, 0.2))
	number.add_theme_constant_override("outline_size", 4)
	row.add_child(number)

	for col in GameConfig.COLUMNS:
		var slot := RoomSlot.new()
		slot.setup(col, floor_num)
		slot.pressed.connect(_on_slot_pressed)
		row.add_child(slot)
		_slots.append(slot)
	return row


func _build_bottom_bar() -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)

	var hint := _make_label(12, Color(0.1, 0.12, 0.2))
	hint.text = "Tap a slot to build, upgrade or unlock."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)

	# Debug helpers only appear when running from the editor.
	if OS.is_debug_build():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		var add_money := Button.new()
		add_money.text = "+$1,000 (debug)"
		add_money.pressed.connect(func() -> void: GameState.debug_add_money(1000.0))
		row.add_child(add_money)
		var reset := Button.new()
		reset.text = "Reset save (debug)"
		reset.pressed.connect(func() -> void: GameState.reset_game())
		row.add_child(reset)
		box.add_child(row)
	return box


# --- Placeholder decor (used when the PNG is missing) ------------------------

func _make_decor(texture_path: String, decor_size: Vector2, draw_fn: Callable) -> Control:
	var tex: Texture2D = Assets.texture(texture_path)
	if tex != null:
		var rect := TextureRect.new()
		rect.texture = tex
		rect.custom_minimum_size = decor_size
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_SCALE
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return rect

	var placeholder := Control.new()
	placeholder.custom_minimum_size = decor_size
	placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placeholder.draw.connect(draw_fn.bind(placeholder))
	return placeholder


func _draw_roof(canvas: Control) -> void:
	var w: float = canvas.size.x
	var h: float = canvas.size.y
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(0, h), Vector2(14, 4), Vector2(w - 14, 4), Vector2(w, h)]), Color("6b4f7a"))
	canvas.draw_rect(Rect2(0, h - 4, w, 4), Color("4c3659"))


func _draw_ground(canvas: Control) -> void:
	var w: float = canvas.size.x
	var h: float = canvas.size.y
	canvas.draw_rect(Rect2(-6, 0, w + 12, h), Color("5a7d4a"))
	canvas.draw_rect(Rect2(-6, 0, w + 12, 4), Color("7fb069"))


# --- Updates ---------------------------------------------------------------

func _refresh() -> void:
	_money_label.text = "$ %s" % Util.format_number(GameState.money)
	# Round each part first so the displayed numbers always add up.
	var rent: float = roundf(GameState.rent_per_min())
	var upkeep: float = roundf(GameState.upkeep_per_min())
	_income_label.text = "Net +$%s/min   (rent %s - upkeep %s)" % [
		Util.format_number(rent - upkeep), Util.format_number(rent), Util.format_number(upkeep)]
	_rooms_label.text = "Rooms %d / %d     Floors %d / %d" % [
		GameState.rooms.size(), GameState.total_slots(),
		GameState.floors_unlocked, GameConfig.MAX_FLOORS]
	for slot: RoomSlot in _slots:
		slot.refresh()


func _on_slot_pressed(col: int, floor_num: int) -> void:
	_popup.open_slot(col, floor_num)


func _show_toast(text: String) -> void:
	_toast.text = text
	_toast.modulate.a = 1.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.6)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.4)


func _make_label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
