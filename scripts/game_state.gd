extends Node
## Holds all game state and enforces the economy rules.
## Registered as the "GameState" autoload. The UI only reads from here and
## calls the action methods (build_room, upgrade_room, unlock_floor).

signal state_changed
signal message(text: String)

var money: float = GameConfig.START_MONEY
var floors_unlocked: int = GameConfig.START_FLOORS
## "col,floor" -> room Dictionary
## room = {col, floor, level, tenant, pet_type, pet_name, variant}
var rooms: Dictionary = {}

var _rng := RandomNumberGenerator.new()
var _ui_timer: float = 0.0
var _save_timer: float = 0.0


func _ready() -> void:
	_rng.randomize()
	load_game()


func _process(delta: float) -> void:
	var dt: float = minf(delta, 1.0)
	money = maxf(0.0, money + net_income_per_min() / 60.0 * dt)

	_ui_timer += dt
	if _ui_timer >= 0.25:
		_ui_timer = 0.0
		state_changed.emit()

	_save_timer += dt
	if _save_timer >= GameConfig.AUTOSAVE_INTERVAL:
		_save_timer = 0.0
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		save_game()


# --- Queries ---------------------------------------------------------------

static func slot_key(col: int, floor_num: int) -> String:
	return "%d,%d" % [col, floor_num]


func has_room(col: int, floor_num: int) -> bool:
	return rooms.has(slot_key(col, floor_num))


func get_room(col: int, floor_num: int) -> Dictionary:
	return rooms.get(slot_key(col, floor_num), {})


func total_slots() -> int:
	return GameConfig.COLUMNS * GameConfig.MAX_FLOORS


func pet_info(room: Dictionary) -> Dictionary:
	return GameConfig.PETS[room["pet_type"]]


func room_rent(room: Dictionary) -> float:
	var level: int = room["level"]
	var pet: Dictionary = pet_info(room)
	return GameConfig.BASE_RENT_PER_MIN * pow(GameConfig.RENT_GROWTH, level - 1) * float(pet["rent_mult"])


func room_upkeep(room: Dictionary) -> float:
	var level: int = room["level"]
	var pet: Dictionary = pet_info(room)
	return GameConfig.BASE_UPKEEP_PER_MIN * pow(GameConfig.UPKEEP_GROWTH, level - 1) * float(pet["upkeep_mult"])


## Cost to go from the room's current level to the next one.
func upgrade_cost(room: Dictionary) -> float:
	var level: int = room["level"]
	var pet: Dictionary = pet_info(room)
	var raw: float = GameConfig.BASE_UPGRADE_COST * pow(GameConfig.UPGRADE_GROWTH, level - 1) * float(pet["upgrade_mult"])
	return roundf(raw / 10.0) * 10.0


func floor_unlock_cost(floor_num: int) -> float:
	return float(GameConfig.FLOOR_UNLOCK_COST[floor_num - 1])


func rent_per_min() -> float:
	var total: float = 0.0
	for room: Dictionary in rooms.values():
		total += room_rent(room)
	return total


func upkeep_per_min() -> float:
	var total: float = 0.0
	for room: Dictionary in rooms.values():
		total += room_upkeep(room)
	return total


func net_income_per_min() -> float:
	return rent_per_min() - upkeep_per_min()


# --- Actions ---------------------------------------------------------------

func build_room(col: int, floor_num: int) -> bool:
	if not _is_valid_slot(col, floor_num):
		return false
	if floor_num > floors_unlocked:
		message.emit("That floor is still locked.")
		return false
	if has_room(col, floor_num):
		message.emit("There is already a room here.")
		return false
	if money < GameConfig.ROOM_BUILD_COST:
		message.emit("Not enough money.")
		return false

	money -= GameConfig.ROOM_BUILD_COST
	var room: Dictionary = _create_room(col, floor_num)
	rooms[slot_key(col, floor_num)] = room
	message.emit("%s moved in with %s the %s!" % [
		room["tenant"], room["pet_name"], pet_info(room)["label"]])
	state_changed.emit()
	save_game()
	return true


func upgrade_room(col: int, floor_num: int) -> bool:
	if not has_room(col, floor_num):
		return false
	var room: Dictionary = get_room(col, floor_num)
	if int(room["level"]) >= GameConfig.MAX_ROOM_LEVEL:
		message.emit("This room is already at max level.")
		return false
	var cost: float = upgrade_cost(room)
	if money < cost:
		message.emit("Not enough money.")
		return false

	money -= cost
	room["level"] = int(room["level"]) + 1
	message.emit("Room upgraded to level %d!" % int(room["level"]))
	state_changed.emit()
	save_game()
	return true


func unlock_floor(floor_num: int) -> bool:
	if floor_num != floors_unlocked + 1 or floor_num > GameConfig.MAX_FLOORS:
		message.emit("Unlock the floor below first.")
		return false
	var cost: float = floor_unlock_cost(floor_num)
	if money < cost:
		message.emit("Not enough money.")
		return false

	money -= cost
	floors_unlocked = floor_num
	message.emit("Floor %d unlocked!" % floor_num)
	state_changed.emit()
	save_game()
	return true


func reset_game() -> void:
	money = GameConfig.START_MONEY
	floors_unlocked = GameConfig.START_FLOORS
	rooms.clear()
	save_game()
	state_changed.emit()


func debug_add_money(amount: float) -> void:
	money += amount
	state_changed.emit()


# --- Save / load -----------------------------------------------------------

func save_game() -> void:
	var data: Dictionary = {
		"version": GameConfig.SAVE_VERSION,
		"money": money,
		"floors_unlocked": floors_unlocked,
		"rooms": rooms.values(),
		"saved_at": Time.get_unix_time_from_system(),
	}
	var file := FileAccess.open(GameConfig.SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write save file: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data))


func load_game() -> void:
	if not FileAccess.file_exists(GameConfig.SAVE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(GameConfig.SAVE_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Save file is corrupted, starting a new game.")
		return

	var data: Dictionary = parsed
	money = maxf(0.0, float(data.get("money", GameConfig.START_MONEY)))
	floors_unlocked = clampi(int(data.get("floors_unlocked", GameConfig.START_FLOORS)), 1, GameConfig.MAX_FLOORS)

	rooms.clear()
	var saved_rooms: Variant = data.get("rooms", [])
	if typeof(saved_rooms) == TYPE_ARRAY:
		for entry: Variant in saved_rooms:
			var room: Dictionary = _sanitize_room(entry)
			if not room.is_empty():
				rooms[slot_key(room["col"], room["floor"])] = room
	state_changed.emit()


# --- Internals -------------------------------------------------------------

func _is_valid_slot(col: int, floor_num: int) -> bool:
	return col >= 0 and col < GameConfig.COLUMNS and floor_num >= 1 and floor_num <= GameConfig.MAX_FLOORS


func _create_room(col: int, floor_num: int) -> Dictionary:
	var pet_type: String = _pick_pet_type()
	var colors: Array = GameConfig.PETS[pet_type]["colors"]
	return {
		"col": col,
		"floor": floor_num,
		"level": 1,
		"tenant": GameConfig.TENANT_NAMES[_rng.randi_range(0, GameConfig.TENANT_NAMES.size() - 1)],
		"pet_type": pet_type,
		"pet_name": GameConfig.PET_NAMES[_rng.randi_range(0, GameConfig.PET_NAMES.size() - 1)],
		"variant": _rng.randi_range(0, colors.size() - 1),
	}


func _pick_pet_type() -> String:
	var total: int = 0
	for pet_type: String in GameConfig.PETS:
		total += int(GameConfig.PETS[pet_type]["weight"])
	var roll: int = _rng.randi_range(1, total)
	for pet_type: String in GameConfig.PETS:
		roll -= int(GameConfig.PETS[pet_type]["weight"])
		if roll <= 0:
			return pet_type
	return "cat"


## Validates one saved room entry. Returns {} if it cannot be used.
func _sanitize_room(entry: Variant) -> Dictionary:
	if typeof(entry) != TYPE_DICTIONARY:
		return {}
	var src: Dictionary = entry
	var col: int = int(src.get("col", -1))
	var floor_num: int = int(src.get("floor", -1))
	if not _is_valid_slot(col, floor_num) or floor_num > floors_unlocked:
		return {}

	var pet_type: String = str(src.get("pet_type", "cat"))
	if not GameConfig.PETS.has(pet_type):
		pet_type = "cat"
	var colors: Array = GameConfig.PETS[pet_type]["colors"]

	return {
		"col": col,
		"floor": floor_num,
		"level": clampi(int(src.get("level", 1)), 1, GameConfig.MAX_ROOM_LEVEL),
		"tenant": str(src.get("tenant", "Tenant")),
		"pet_type": pet_type,
		"pet_name": str(src.get("pet_name", "Pet")),
		"variant": clampi(int(src.get("variant", 0)), 0, colors.size() - 1),
	}
