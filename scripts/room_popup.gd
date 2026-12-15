class_name RoomPopup
extends Control
## Modal dialog opened when a slot is tapped. Its content depends on the slot:
## locked floor -> unlock offer, empty slot -> build offer, room -> details/upgrade.

var _col: int = 0
var _floor: int = 1
var _box: VBoxContainer


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	Util.fill(self)

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(_on_dim_input)
	add_child(dim)
	Util.fill(dim)

	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	Util.fill(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(280, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1f2433")
	style.border_color = Color("ffd54a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 8)
	panel.add_child(_box)


func open_slot(col: int, floor_num: int) -> void:
	_col = col
	_floor = floor_num
	_render()
	visible = true


func close() -> void:
	visible = false


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _on_dim_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed:
		close()


# --- Content ---------------------------------------------------------------

func _render() -> void:
	for child: Node in _box.get_children():
		_box.remove_child(child)
		child.queue_free()

	if _floor > GameState.floors_unlocked:
		_render_locked()
	elif GameState.has_room(_col, _floor):
		_render_room()
	else:
		_render_empty()


func _render_locked() -> void:
	_add_title("Floor %d is locked" % _floor)
	if _floor == GameState.floors_unlocked + 1:
		var cost: float = GameState.floor_unlock_cost(_floor)
		_add_text("Unlock this floor to build %d more rooms." % GameConfig.COLUMNS)
		_add_button("Unlock floor  ($%s)" % Util.format_number(cost), _on_unlock_pressed)
	else:
		_add_text("Unlock floor %d first." % (GameState.floors_unlocked + 1))
	_add_button("Close", close)


func _render_empty() -> void:
	_add_title("Build a room")
	_add_text("Floor %d, slot %d" % [_floor, _col + 1])
	_add_text("A tenant and their pet move in as soon as the room is built.")
	_add_button("Build  ($%s)" % Util.format_number(GameConfig.ROOM_BUILD_COST), _on_build_pressed)
	_add_button("Cancel", close)


func _render_room() -> void:
	var room: Dictionary = GameState.get_room(_col, _floor)
	var pet: Dictionary = GameState.pet_info(room)
	var level: int = room["level"]
	# Round each part first so the displayed numbers always add up.
	var rent: float = roundf(GameState.room_rent(room))
	var upkeep: float = roundf(GameState.room_upkeep(room))

	_add_title("%s the %s" % [room["pet_name"], pet["label"]])
	_add_text("Owner: %s\nFloor %d, slot %d  |  Level %d / %d" % [
		room["tenant"], _floor, _col + 1, level, GameConfig.MAX_ROOM_LEVEL])
	_add_text("Pet perk: %s" % pet["perk"])
	_add_text("Rent  +$%s /min\nUpkeep  -$%s /min\nNet  +$%s /min" % [
		Util.format_number(rent), Util.format_number(upkeep), Util.format_number(rent - upkeep)])

	if level < GameConfig.MAX_ROOM_LEVEL:
		var cost: float = GameState.upgrade_cost(room)
		_add_button("Upgrade to Lv %d  ($%s)" % [level + 1, Util.format_number(cost)], _on_upgrade_pressed)
	else:
		_add_text("Max level reached.")
	_add_button("Close", close)


# --- Actions ---------------------------------------------------------------

func _on_build_pressed() -> void:
	if GameState.build_room(_col, _floor):
		close()


func _on_upgrade_pressed() -> void:
	if GameState.upgrade_room(_col, _floor):
		_render()


func _on_unlock_pressed() -> void:
	if GameState.unlock_floor(_floor):
		close()


# --- Widget helpers --------------------------------------------------------

func _add_title(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color("ffd54a"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(label)


func _add_text(text: String) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 13)
	_box.add_child(label)


func _add_button(text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 38)
	button.pressed.connect(callback)
	_box.add_child(button)
